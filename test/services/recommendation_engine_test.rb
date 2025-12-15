require "test_helper"

class RecommendationEngineTest < ActiveSupport::TestCase
  def setup
    @user = User.create!(email: "test@example.com", password: "password")
  end

  # checks that the engine recommends action/shounen anime correctly
  test "generates recommendations for action/shounen preferences" do
    # Create test anime with specific genres
    naruto = Anime.create!(
      title: "Naruto",
      genres: "Action, Adventure, Shounen",
      score: 8.3,
      mal_id: 20
    )
    one_piece = Anime.create!(
      title: "One Piece",
      genres: "Action, Adventure, Shounen",
      score: 8.7,
      mal_id: 21
    )
    attack_on_titan = Anime.create!(
      title: "Attack on Titan",
      genres: "Action, Drama, Fantasy, Shounen",
      score: 9.0,
      mal_id: 16498
    )
    your_lie_in_april = Anime.create!(
      title: "Your Lie in April",
      genres: "Drama, Music, Romance, Shounen",
      score: 8.6,
      mal_id: 23273
    )
    k_on = Anime.create!(
      title: "K-On!",
      genres: "Comedy, Music, Slice of Life",
      score: 7.8,
      mal_id: 5680
    )

    # User favorites/watchlists action/shounen anime
    @user.favorites.create(anime: naruto)
    @user.favorites.create(anime: one_piece)
    @user.watchlists.create(anime: attack_on_titan)

    # Create similar users who also like action/shounen
    similar_user = User.create!(email: "similar@example.com", password: "password")
    similar_user.favorites.create(anime: naruto)
    similar_user.favorites.create(anime: attack_on_titan)
    similar_user.favorites.create(anime: your_lie_in_april)

    # Generate recommendations
    engine = RecommendationEngine.new(@user)
    engine.generate_recommendations

    recommendations = @user.recommendations.order(:rank).includes(:anime)

    # Print detailed breakdown for analysis
    puts "\n" + "="*80
    puts "RECOMMENDATION ANALYSIS FOR ACTION/SHOUNEN USER"
    puts "="*80
    puts "\nUser's Current List:"
    puts "- #{naruto.title} (#{naruto.genres})"
    puts "- #{one_piece.title} (#{one_piece.genres})"
    puts "- #{attack_on_titan.title} (#{attack_on_titan.genres})"

    puts "\n#{recommendations.count} Recommendations Generated:"
    puts "-"*80

    recommendations.each do |rec|
      puts "\n#{rec.rank}. #{rec.anime.title} (Score: #{rec.score.round(2)})"
      puts "   Genres: #{rec.anime.genres}"
      puts "   MAL Score: #{rec.anime.score}"
      puts "   Score Breakdown:"
      rec.score_breakdown.each do |signal, value|
        percentage = (value * 100).round(1)
        weighted = (value * RecommendationEngine::WEIGHTS[signal.to_sym] * 100).round(1)
        puts "     - #{signal.capitalize}: #{percentage}% (weighted: #{weighted}%)"
      end
    end
    puts "="*80 + "\n"

    # Assertions
    assert recommendations.count > 0, "Should generate recommendations"
    user_anime_ids = (@user.favorited_anime_ids + @user.watchlisted_anime_ids)
    recommendations.each do |rec|
      assert_not_includes user_anime_ids, rec.anime.id, "Should not recommend anime user already has"
    end
  end

  test "generates recommendations for romance/drama preferences" do
    clannad = Anime.create!(
      title: "Clannad: After Story",
      genres: "Drama, Romance, Slice of Life, Supernatural",
      score: 9.0,
      mal_id: 4181
    )
    toradora = Anime.create!(
      title: "Toradora!",
      genres: "Comedy, Drama, Romance, Slice of Life",
      score: 8.4,
      mal_id: 4224
    )
    steins_gate = Anime.create!(
      title: "Steins;Gate",
      genres: "Drama, Sci-Fi, Thriller",
      score: 9.1,
      mal_id: 9253
    )

    Anime.create!(
      title: "Your Name",
      genres: "Drama, Romance, Supernatural",
      score: 8.8,
      mal_id: 32281
    )
    Anime.create!(
      title: "A Silent Voice",
      genres: "Drama, Romance, Slice of Life",
      score: 8.9,
      mal_id: 28851
    )
    Anime.create!(
      title: "Anohana",
      genres: "Drama, Slice of Life, Supernatural",
      score: 8.3,
      mal_id: 9989
    )
    Anime.create!(
      title: "Fruits Basket",
      genres: "Drama, Romance, Slice of Life, Supernatural",
      score: 8.5,
      mal_id: 120
    )
    Anime.create!(
      title: "March Comes in Like a Lion",
      genres: "Drama, Slice of Life",
      score: 8.4,
      mal_id: 31646
    )

    @user.favorites.create(anime: clannad)
    @user.favorites.create(anime: toradora)
    @user.watchlists.create(anime: steins_gate)

    engine = RecommendationEngine.new(@user)
    engine.generate_recommendations

    recommendations = @user.recommendations.order(:rank).includes(:anime)

    puts "\n" + "="*80
    puts "RECOMMENDATION ANALYSIS FOR ROMANCE/DRAMA USER"
    puts "="*80
    puts "\nUser's Current List:"
    @user.favorited_animes.each { |a| puts "- #{a.title} (#{a.genres})" }
    @user.watchlisted_animes.each { |a| puts "- #{a.title} (#{a.genres})" }

    puts "\n#{recommendations.count} Recommendations:"
    recommendations.limit(10).each do |rec|
      puts "\n#{rec.rank}. #{rec.anime.title}"
      puts "   Genres: #{rec.anime.genres}"
      puts "   Total Score: #{rec.score.round(2)}"
      puts "   Genre Match: #{(rec.score_breakdown['genre'] * 100).round(1)}%"
    end
    puts "="*80 + "\n"

    # Check that romance/drama anime are prioritized
    top_5 = recommendations.limit(5).map(&:anime)
    romance_count = top_5.count { |a| a.genres.include?("Romance") || a.genres.include?("Drama") }
    assert romance_count >= 3, "Top 5 should have at least 3 romance/drama anime"
  end

  test "clears recommendations when user removes all anime" do
    anime_1 = Anime.create!(title: "Test Anime", genres: "Action", score: 8.0, mal_id: 999)
    anime_2 = Anime.create!(title: "Test Anime2", genres: "Romance", score: 8.0, mal_id: 234)
    anime_3 = Anime.create!(title: "Test Anime3", genres: "Action", score: 8.5, mal_id: 235)

    @user.favorites.create(anime: anime_1)
    @user.favorites.create(anime: anime_2)

    engine = RecommendationEngine.new(@user)
    engine.generate_recommendations

    assert @user.recommendations.count > 0, "Should have recommendations initially"

    # User clears everything
    @user.favorites.destroy_all
    @user.watchlists.destroy_all
    @user.reload  # Reload to clear cached associations

    # Generate again
    new_engine = RecommendationEngine.new(@user)
    new_engine.generate_recommendations

    # Should clear recommendations
    assert_equal 0, @user.recommendations.count, "Should clear recommendations when user has no anime"
  end
end
