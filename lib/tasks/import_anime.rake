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

  desc "Migrate existing anime from cover_url to Active Storage"
  task :migrate_to_active_storage, [:limit] => :environment do |t, args|
    limit = args[:limit]&.to_i # Optional limit for testing

    puts "🔄 Starting migration of anime images to Active Storage..."
    puts "📊 Finding anime with cover_url but no Active Storage attachment...\n\n"

    # Find anime that have cover_url but no active storage attachment
    anime_to_migrate = Anime.where.not(cover_url: nil).select do |anime|
      !anime.cover_image.attached?
    end

    total = limit ? [anime_to_migrate.count, limit].min : anime_to_migrate.count

    if total == 0
      puts "✅ All anime already have Active Storage attachments!"
      next
    end

    puts "Found #{anime_to_migrate.count} anime to migrate"
    puts "Will migrate: #{total} anime"
    puts "⏱️  Estimated time: ~#{(total * 0.4).round(1)} minutes\n\n"

    migrated_count = 0
    skipped_count = 0
    error_count = 0

    anime_to_migrate.first(total).each do |anime|
      begin
        print "Processing: #{anime.title} (#{anime.id})... "

        # Skip if already has attachment (safety check)
        if anime.cover_image.attached?
          puts "⏭️  Already has attachment"
          skipped_count += 1
          next
        end

        # Download image from cover_url
        if anime.cover_url.present?
          downloaded_image = URI.open(anime.cover_url)

          # Attach to Active Storage
          anime.cover_image.attach(
            io: downloaded_image,
            filename: "#{anime.mal_id}_cover.jpg",
            content_type: "image/jpeg"
          )

          puts "✅ Migrated (#{migrated_count + 1}/#{total})"
          migrated_count += 1
        else
          puts "⚠️  No cover_url"
          skipped_count += 1
        end

        # Small delay to be respectful to CDN
        sleep(0.1)
      rescue => e
        puts "❌ Error: #{e.message}"
        error_count += 1
      end
    end

    puts "\n" + "="*50
    puts "✨ Migration complete!"
    puts "📊 Migrated: #{migrated_count}"
    puts "⏭️  Skipped: #{skipped_count}"
    puts "❌ Errors: #{error_count}"
    puts "="*50
    puts "\n💡 Tip: Run again to retry any errors"
  end

  desc "Migrate a small sample (10 anime) for testing"
  task migrate_sample: :environment do
    Rake::Task["anime:migrate_to_active_storage"].invoke(10)
  end

  private

  def parse_date(date_string)
    return nil if date_string.nil?
    Date.parse(date_string)
  rescue ArgumentError
    nil
  end
end
