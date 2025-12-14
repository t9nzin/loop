class RecommendationEngine
  WEIGHTS = {
    genre: 0.35,
    collaborative: 0.25,
    rating: 0.20,
    popularity: 0.20
  }.freeze

  MIN_USER_DATA_THRESHOLD = 2  # Minimum favorites/watchlist items
  RECOMMENDATIONS_TO_GENERATE = 20  # Store top 20 per user
  SIMILAR_USERS_LIMIT = 20
  COLD_START_LIMIT = 15  # Show 15 popular anime for new users
  CANDIDATE_LIMIT = 200  # Limit candidates for performance

  def initialize(user)
    @user = user
    @user_anime_ids = compute_user_anime_ids
  end

  # main entry point
  def generate_recommendations
    # cold start problem -- for new users w/ fewer than 2 favorites/wl items,
    # take the generate_cold_start_recommendations short cut
    # return generate_cold_start_recommendations if cold_start_user?

    candidate_anime = fetch_candidate_anime
    scored_anime = score_all_candidates(candidate_anime)

    save_recommendations(scored_anime.take(RECOMMENDATIONS_TO_GENERATE))
  end

  private

  # def cold_start_user?
  #   @user_anime_ids.size < MIN_USER_DATA_THRESHOLD
  # end

  def compute_user_anime_ids
    (@user.favorited_anime_ids + @user.watchlisted_anime_ids).uniq
  end

  # def generate_cold_start_recommendations
  #   # returns top 15 popular anime by MAL score
  #   # excludes anything already on their watchlist
  #   # stores with a simple popularity-based score
  #   popular_anime = Anime.popular
  #                       .where.not(id: @user_anime_ids)
  #                       .limit(COLD_START_LIMIT)
  #                       .to_a

  #   save_cold_start_recommendations(popular_anime)
  # end

  # def save_cold_start_recommendations(anime_list)
  #   Recommendation.transaction do
  #     # Delete old recommendations
  #     @user.recommendations.destroy_all

  #     # Insert new recommendations
  #     anime_list.each_with_index do |anime, index|
  #       Recommendation.create!(
  #         user: @user,
  #         anime: anime,
  #         score: (anime.score || 5.0) * 10,  # Convert MAL 0-10 to our 0-100
  #         rank: index + 1,
  #         score_breakdown: { popularity: 1.0, genre: 0, collaborative: 0, rating: 0 },
  #         computed_at: Time.current
  #       )
  #     end
  #   end
  # end

  def fetch_candidate_anime
    # Combine multiple strategies
    genre_candidates = fetch_genre_based_candidates
    collab_candidates = fetch_collaborative_candidates
    popular_candidates = fetch_popular_candidates

    # Combine and deduplicate
    (genre_candidates + collab_candidates + popular_candidates)
      .uniq
      .reject { |anime| @user_anime_ids.include?(anime.id) }
      .take(CANDIDATE_LIMIT)
  end

  def fetch_genre_based_candidates
    # Get user's top genres
    user_genres = extract_user_genres
    return [] if user_genres.empty?

    # Get top 3 genres
    top_genres = user_genres.sort_by { |_, count| -count }.take(3).map(&:first)

    # Fetch quality anime from these genres
    Anime.where(genre: top_genres)
         .where("score >= ?", 7.0)
         .where.not(id: @user_anime_ids)
         .order(score: :desc)
         .limit(80)
         .to_a
  end

  def fetch_collaborative_candidates
    similar_users = find_similar_users
    return [] if similar_users.empty?

    # Get anime favorited by similar users
    Anime.joins(:favorites)
         .where(favorites: { user_id: similar_users.map(&:id) })
         .where.not(id: @user_anime_ids)
         .group("animes.id")
         .select("animes.*, COUNT(favorites.id) as similar_user_count")
         .order("similar_user_count DESC")
         .limit(60)
         .to_a
  end

  def fetch_popular_candidates
    Anime.popular
         .where.not(id: @user_anime_ids)
         .limit(60)
         .to_a
  end

  def find_similar_users
    return [] if @user_anime_ids.empty?

    min_overlap = [ 3, (@user_anime_ids.size * 0.2).ceil ].max

    User.joins(:favorites)
        .where(favorites: { anime_id: @user_anime_ids })
        .where.not(id: @user.id)
        .group("users.id")
        .having("COUNT(DISTINCT favorites.anime_id) >= ?", min_overlap)
        .select("users.*, COUNT(DISTINCT favorites.anime_id) as overlap")
        .order("overlap DESC")
        .limit(SIMILAR_USERS_LIMIT)
        .to_a
  end

  def score_all_candidates(candidates)
    candidates.map do |anime|
      score_breakdown = {
        genre: calculate_genre_score(anime),
        collaborative: calculate_collaborative_score(anime),
        rating: calculate_rating_score(anime),
        popularity: calculate_popularity_score(anime)
      }

      final_score = score_breakdown.sum { |signal, score| score * WEIGHTS[signal] }

      {
        anime: anime,
        score: final_score * 100,
        breakdown: score_breakdown
      }
    end.sort_by { |result| -result[:score] }
  end

  def calculate_genre_score(anime)
    return 0 unless anime.genres.present?

    user_genre_scores = extract_user_genres
    return 0 if user_genre_scores.empty?

    # Normalize genre scores
    total_items = @user_anime_ids.size.to_f
    normalized_scores = user_genre_scores.transform_values { |count| count / total_items }

    # Calculate overlap score
    anime_genres = anime.genres.split(",").map(&:strip)
    genre_score = anime_genres.sum { |g| normalized_scores[g] || 0 } / anime_genres.size.to_f

    # Apply recency boost
    recent_boost = calculate_recency_boost(anime.genre)
    genre_score * recent_boost
  end

  def calculate_recency_boost(primary_genre)
    recent_favorites = @user.favorites.where("created_at > ?", 30.days.ago)
    recent_genre_anime = recent_favorites.joins(:anime).where(animes: { genre: primary_genre })

    recent_genre_anime.exists? ? 1.2 : 1.0
  end

  def extract_user_genres
    @user_genres ||= begin
      all_genres = @user.favorited_animes.pluck(:genres) + @user.watchlisted_animes.pluck(:genres)
      all_genres.compact
                .flat_map { |g| g.split(",").map(&:strip) }
                .each_with_object(Hash.new(0)) { |genre, counts| counts[genre] += 1 }
    end
  end

  def calculate_collaborative_score(anime)
    # Check if anime has similar_user_count attribute (from query)
    return 0 unless anime.respond_to?(:similar_user_count)

    similar_user_count = anime.try(:similar_user_count) || 0
    return 0 if similar_user_count.zero?

    # Find max count among all candidates for normalization
    max_count = SIMILAR_USERS_LIMIT.to_f
    similar_user_count.to_f / max_count
  end

  def calculate_rating_score(anime)
    user_reviews = @user.reviews.includes(:anime)
    return 0.5 if user_reviews.empty?  # Neutral score if no reviews

    avg_user_rating = user_reviews.average(:rating).to_f
    return 0.5 if avg_user_rating.zero?

    # Normalize anime MAL score to 1-5 scale (MAL uses 0-10)
    anime_score_normalized = (anime.score || 5.0) / 2.0

    # Calculate difference
    rating_difference = (anime_score_normalized - avg_user_rating).abs
    rating_score = [ 1.0 - (rating_difference / 5.0), 0 ].max

    # Boost if user rates highly AND anime has high score
    if avg_user_rating >= 4.0 && anime.score.to_f >= 8.0
      rating_score *= 1.3
      rating_score = [ rating_score, 1.0 ].min  # Cap at 1.0
    end

    rating_score
  end

  def calculate_popularity_score(anime)
    return 0.5 unless anime.score.present?

    # Normalize MAL score (0-10) to 0-1
    popularity_score = anime.score / 10.0

    # Boost recent anime (last 2 years)
    if anime.aired_from && anime.aired_from >= 2.years.ago
      popularity_score *= 1.15
      popularity_score = [ popularity_score, 1.0 ].min  # Cap at 1.0
    end

    # Slight penalty for very old anime (> 10 years) unless user prefers classics
    if anime.aired_from && anime.aired_from < 10.years.ago && !user_prefers_classics?
      popularity_score *= 0.9
    end

    popularity_score
  end

  def user_prefers_classics?
    # Check if user has favorited/watched old anime (> 10 years)
    classic_cutoff = 10.years.ago
    classic_anime_count = @user.favorited_animes.where("aired_from < ?", classic_cutoff).count +
                         @user.watchlisted_animes.where("aired_from < ?", classic_cutoff).count

    # If 30% or more of their anime are classics, they prefer classics
    (classic_anime_count.to_f / @user_anime_ids.size) >= 0.3
  end

  def save_recommendations(scored_results)
    Recommendation.transaction do
      # Delete old recommendations
      @user.recommendations.destroy_all

      # Insert new recommendations with ranks
      scored_results.each_with_index do |result, index|
        Recommendation.create!(
          user: @user,
          anime: result[:anime],
          score: result[:score],
          rank: index + 1,
          score_breakdown: result[:breakdown],
          computed_at: Time.current
        )
      end
    end

    Rails.logger.info "[RecommendationEngine] Generated #{scored_results.size} recommendations for user #{@user.id}"
  end
end
