class RecommendationEngine
  WEIGHTS = {
    genre: 0.45,
    collaborative: 0.25,
    rating: 0.20,
    popularity: 0.10
  }.freeze

  MIN_USER_DATA_THRESHOLD = 2
  RECOMMENDATIONS_TO_GENERATE = 8
  SIMILAR_USERS_LIMIT = 20
  CANDIDATE_LIMIT = 200

  def initialize(user)
    @user = user
    @user_anime_ids = compute_user_anime_ids
  end

  def generate_recommendations
    return clear_recommendations if insufficient_data?

    candidate_anime = fetch_candidate_anime
    scored_anime = score_all_candidates(candidate_anime)

    save_recommendations(scored_anime.take(RECOMMENDATIONS_TO_GENERATE))
  end

  private

  def insufficient_data?
    @user_anime_ids.size < MIN_USER_DATA_THRESHOLD
  end

  def clear_recommendations
    @user.recommendations.destroy_all
    Rails.logger.info "[RecommendationEngine] Cleared recommendations for user #{@user.id} (no data)"
  end

  # grab list of favourited animes and watchlisted ids
  def compute_user_anime_ids
    (@user.favorited_anime_ids + @user.watchlisted_anime_ids).uniq
  end

  # combine multiple strategies to grab first CANDIDATE_LIMIT animes
  def fetch_candidate_anime
    # combine multiple strategies
    genre_candidates = fetch_genre_based_candidates
    collab_candidates = fetch_collaborative_candidates
    popular_candidates = fetch_popular_candidates

    # combine and deduplicate by anime ID
    (genre_candidates + collab_candidates + popular_candidates)
      .uniq(&:id)
      # filter out anime alr in the user's anime list
      .reject { |anime| @user_anime_ids.include?(anime.id) }
      # grab first CANDIDATE_LIMIT items
      .take(CANDIDATE_LIMIT)
  end

  def fetch_genre_based_candidates
    # get user's top genres (hash of favorited & watchlisted anime)
    user_genres = extract_user_genres

    # get top 3 genres from the hash
    top_genres = user_genres.sort_by { |_, count| -count }.take(3).map(&:first)

    # fetch quality anime from these genres
    Anime.where(genre: top_genres)
         .where("score >= ?", 7.0) # where score is high
         .where.not(id: @user_anime_ids) # user hasnt alr seen
         .order(score: :desc) # sort results by score highest first
         .limit(80) # only take up to 80 anime
         .to_a # convert active record relation to ruby array of anime objects
  end

  # recommend anime based on what similar users liked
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
         .limit(60) # take top 60 animes by similar_user_count
         .to_a
  end

  # super simple, just fetch top 60 popular animes
  def fetch_popular_candidates
    Anime.popular
         # that the user has not already seen
         .where.not(id: @user_anime_ids)
         .limit(60)
         .to_a
  end

  def find_similar_users
    # minimum # of overlapping anime favorites for a user to be similar
    min_overlap = [ 3, (@user_anime_ids.size * 0.2).ceil ].max

    # joins the users table with favorites
    User.joins(:favorites)
        # only consider users who have favorited at least
        # one anime that the current user has favorited
        .where(favorites: { anime_id: @user_anime_ids })
        # exclude the current user from the results
        .where.not(id: @user.id)
        # group by user to count how much overlapping anime each user has w current user
        .group("users.id")
        # only keep users w/ # of overlapping favorited anime >= overlap
        .having("COUNT(DISTINCT favorites.anime_id) >= ?", min_overlap)
        # select all user columns plus a computed overlap value
        .select("users.*, COUNT(DISTINCT favorites.anime_id) as overlap")
        .order("overlap DESC")
        .limit(SIMILAR_USERS_LIMIT)
        .to_a
  end

  def score_all_candidates(candidates)
    candidates.map do |anime|
      score_breakdown = {
        genre: calculate_genre_score(anime).to_f,
        collaborative: calculate_collaborative_score(anime).to_f,
        rating: calculate_rating_score(anime).to_f,
        popularity: calculate_popularity_score(anime).to_f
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

    # get user genre counts
    user_genre_scores = extract_user_genres

    # normalize genre scores to %
    total_items = @user_anime_ids.size.to_f
    normalized_scores = user_genre_scores.transform_values { |count| count / total_items }

    # calculate overlap score - how closely anime aligns with user's preferred genres
    anime_genres = anime.genres.split(",").map(&:strip)
    genre_score = anime_genres.sum { |g| normalized_scores[g] || 0 } / anime_genres.size.to_f

    # apply recency boost - multiply by recent boost to adjust score upward
    # if the genre is "hot" for user rn
    recent_boost = calculate_recency_boost(anime.genre)
    genre_score * recent_boost
  end

  def calculate_recency_boost(primary_genre)
    recent_favorites = @user.favorites.where("favorites.created_at > ?", 30.days.ago)
    # contains users recent favorites of that genre
    recent_genre_anime = recent_favorites.joins(:anime).where(animes: { genre: primary_genre })
    # check if there are any recent favorites of this genre, if yess, give 20% boost
    recent_genre_anime.exists? ? 1.2 : 1.0
  end

  # ||= ensures computation runs only once per object
  # if @user_genres already exists, it returns it immediately
  def extract_user_genres
    @user_genres ||= begin
      # get array of genre strings from favorited and watchlisted animes
      all_genres = @user.favorited_animes.pluck(:genres) + @user.watchlisted_animes.pluck(:genres)
      # remove nils, split multiple genres into individual, count occurrences to
      # return a final hash like: { "Action" => 5, "Adventure" => 3, "Comedy" => 4}
      all_genres.compact
                .flat_map { |g| g.split(",").map(&:strip) }
                .each_with_object(Hash.new(0)) { |genre, counts| counts[genre] += 1 }
    end
  end

  def calculate_collaborative_score(anime)
    # check if anime has similar_user_count attribute (from query)
    # if it doesnt, cant compute a collaborative score, so return 0
    # skip if no collaborative info is available
    return 0 unless anime.respond_to?(:similar_user_count)

    # skip if no similar users interacted with this anime
    similar_user_count = anime.try(:similar_user_count) || 0
    return 0 if similar_user_count.zero?

    # normalize count relative to max simialr users threshold
    max_count = SIMILAR_USERS_LIMIT.to_f
    similar_user_count.to_f / max_count
  end

  def calculate_rating_score(anime)
    user_reviews = @user.reviews.includes(:anime)
    return 0.5 if user_reviews.empty?  # neutral score if no reviews

    avg_user_rating = user_reviews.average(:rating).to_f
    return 0.5 if avg_user_rating.zero?

    # normalize anime MAL score to 1-5 scale (MAL uses 0-10)
    anime_score_normalized = (anime.score || 5.0) / 2.0

    # calculate difference
    rating_difference = (anime_score_normalized - avg_user_rating).abs
    rating_score = [ 1.0 - (rating_difference / 5.0), 0 ].max

    # boost if user rates highly AND anime has high score
    if avg_user_rating >= 4.0 && anime.score.to_f >= 8.0
      rating_score *= 1.3
      rating_score = [ rating_score, 1.0 ].min
    end

    rating_score
  end

  def calculate_popularity_score(anime)
    return 0.5 unless anime.score.present?

    popularity_score = anime.score / 10.0

    if anime.aired_from && anime.aired_from >= 2.years.ago
      popularity_score *= 1.15
      popularity_score = [ popularity_score, 1.0 ].min
    end

    popularity_score
  end

  def save_recommendations(scored_results)
    Recommendation.transaction do
      @user.recommendations.destroy_all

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
