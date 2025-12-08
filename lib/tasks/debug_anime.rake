namespace :anime do
  desc "Debug anime image status"
  task debug_images: :environment do
    total = Anime.count
    with_url = Anime.where.not(cover_url: nil).count
    without_url = Anime.where(cover_url: nil).count

    with_attachment = Anime.all.select { |a| a.cover_image.attached? }.count

    puts "="*50
    puts "📊 Anime Image Status Report"
    puts "="*50
    puts "Total anime: #{total}"
    puts "With cover_url: #{with_url}"
    puts "Without cover_url (NULL): #{without_url}"
    puts "With Active Storage attachment: #{with_attachment}"
    puts "="*50

    if without_url > 0
      puts "\n⚠️  WARNING: #{without_url} anime have NULL cover_url!"
      puts "These anime need to be re-imported or have cover_url populated."
    end

    needs_migration = Anime.where.not(cover_url: nil).select { |a| !a.cover_image.attached? }.count
    if needs_migration > 0
      puts "\n🔄 #{needs_migration} anime still need to be migrated to Active Storage"
    end
  end
end
