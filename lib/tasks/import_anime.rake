require 'open-uri'

namespace :anime do
  desc "Import anime from Jikan API"
  task :import, [:limit] => :environment do |t, args|
    limit = args[:limit]&.to_i || 2000
    service = JikanApiService.new

    # Excluded genres
    excluded_genres = ['Ecchi', 'Boys Love', 'Award Winning', 'Avant Garde', 'Girls Love', 'Gourmet', 'Hentai']

    puts "🎬 Starting anime import (limit: #{limit} anime)..."
    puts "🚫 Excluding genres: #{excluded_genres.join(', ')}"
    puts "⏱️  This will take approximately #{(limit / 25 * 0.4).round(1)} minutes due to rate limiting\n\n"

    imported_count = 0
    skipped_count = 0
    excluded_count = 0
    error_count = 0
    page = 1

    loop do
      break if imported_count >= limit

      puts "📄 Fetching page #{page}..."
      result = service.fetch_anime_list(page: page, limit: 25)

      unless result
        puts "❌ Failed to fetch page #{page}, stopping import"
        break
      end

      anime_list = result["data"]
      break if anime_list.empty?

      anime_list.each do |anime_data|
        break if imported_count >= limit

        mal_id = anime_data["mal_id"]

        # Skip if already exists
        if Anime.exists?(mal_id: mal_id)
          skipped_count += 1
          next
        end

        begin
          # Extract genres
          genres_array = anime_data["genres"]&.map { |g| g["name"] } || []

          # Skip if contains any excluded genre
          if (genres_array & excluded_genres).any?
            excluded_count += 1
            next
          end

          primary_genre = genres_array.first || "Unknown"
          image_url = anime_data.dig("images", "jpg", "large_image_url")

          # Create anime record
          anime = Anime.create!(
            mal_id: mal_id,
            title: anime_data["title"],
            synopsis: anime_data["synopsis"],
            score: anime_data["score"],
            episodes: anime_data["episodes"],
            status: anime_data["status"],
            aired_from: parse_date(anime_data.dig("aired", "from")),
            cover_url: image_url, # Keep as fallback
            genre: primary_genre,
            genres: genres_array.join(", ")
          )

          # Download and attach the cover image using Active Storage
          if image_url.present?
            begin
              downloaded_image = URI.open(image_url)
              anime.cover_image.attach(
                io: downloaded_image,
                filename: "#{anime.mal_id}_cover.jpg",
                content_type: "image/jpeg"
              )
            rescue => e
              puts "  ⚠️  Failed to download image for #{anime.title}: #{e.message}"
            end
          end

          imported_count += 1
          print "✅ Imported: #{anime_data['title']} (#{imported_count}/#{limit})\n"
        rescue StandardError => e
          error_count += 1
          puts "❌ Error importing anime #{mal_id}: #{e.message}"
        end
      end

      # Check if there are more pages
      pagination = result["pagination"]
      break unless pagination["has_next_page"]

      page += 1
    end

    puts "\n" + "="*50
    puts "✨ Import complete!"
    puts "📊 Imported: #{imported_count}"
    puts "⏭️  Skipped (already exist): #{skipped_count}"
    puts "🚫 Excluded (filtered genres): #{excluded_count}"
    puts "❌ Errors: #{error_count}"
    puts "="*50
  end

  desc "Import top 100 popular anime (quick test)"
  task import_sample: :environment do
    Rake::Task["anime:import"].invoke(100)
  end

  private

  def parse_date(date_string)
    return nil if date_string.nil?
    Date.parse(date_string)
  rescue ArgumentError
    nil
  end
end
