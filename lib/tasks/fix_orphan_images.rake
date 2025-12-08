require 'open-uri'

namespace :anime do
  desc "Fix orphan Active Storage attachments (DB records without S3 files)"
  task fix_orphans: :environment do
    puts "🔍 Scanning for orphan attachments...\n"
    puts "This will check if S3 files actually exist for each attachment\n\n"

    orphan_count = 0
    fixed_count = 0
    error_count = 0
    checked_count = 0

    Anime.includes(cover_image_attachment: :blob).find_each do |anime|
      next unless anime.cover_image.attached?

      checked_count += 1
      print "Checking #{anime.title} (#{checked_count})... "

      begin
        # Try to check if the S3 file exists
        key = anime.cover_image.blob.key
        exists = anime.cover_image.blob.service.exist?(key)

        if exists
          puts "✅ OK"
        else
          raise "File not in S3"
        end
      rescue => e
        # File doesn't exist in S3 - orphan!
        orphan_count += 1
        puts "❌ ORPHAN"

        begin
          # Delete orphan attachment
          anime.cover_image.purge_later

          # Re-upload from cover_url
          if anime.cover_url.present?
            downloaded_image = URI.open(anime.cover_url)
            anime.cover_image.attach(
              io: downloaded_image,
              filename: "#{anime.mal_id}_cover.jpg",
              content_type: "image/jpeg"
            )
            puts "   ✅ Fixed! Re-uploaded"
            fixed_count += 1
          else
            puts "   ⚠️  No cover_url available"
          end

          sleep(0.15) # Throttle
        rescue => upload_error
          puts "   ❌ Error: #{upload_error.message}"
          error_count += 1
        end
      end
    end

    puts "\n" + "="*60
    puts "✨ Scan complete!"
    puts "📊 Checked: #{checked_count} anime"
    puts "🗑️  Found: #{orphan_count} orphans"
    puts "✅ Fixed: #{fixed_count}"
    puts "❌ Errors: #{error_count}"
    puts "="*60
  end
end
