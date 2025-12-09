class PagesController < ApplicationController
  def faq
     @faqs = YAML.load_file(Rails.root.join("config/faqs.yml")).map(&:symbolize_keys)
  end

  def landing
  end

  def home
    if user_signed_in?
      load_user_data
      load_recommendations
    else
      initialize_guest_data
    end
  end

  private

  def load_user_data
    @watchlisted_animes = current_user.watchlisted_animes.to_a
    @favorited_animes = current_user.favorited_animes.to_a

    @watchlisted_anime_ids = @watchlisted_animes.map(&:id).to_set
    @favorited_anime_ids = @favorited_animes.map(&:id).to_set
  end

  def initialize_guest_data
    @watchlisted_animes = []
    @watchlisted_anime_ids = Set.new
    @favorited_animes = []
    @favorited_anime_ids = Set.new
    @recommended_animes = []
  end

  def load_recommendations
    # Check if recommendations exist and are fresh
    if Recommendation.fresh_for_user?(current_user)
      # Load cached recommendations
      @recommended_animes = current_user.recommended_animes
                                       .joins(:recommendations)
                                       .where(recommendations: { user_id: current_user.id })
                                       .merge(Recommendation.top(12))  # Show top 12
                                       .to_a
    else
      # Recommendations stale or don't exist - show cold start
      @recommended_animes = load_cold_start_recommendations

      # Trigger background job to generate fresh recommendations
      GenerateRecommendationsJob.perform_later(current_user.id)
    end
  end

  def load_cold_start_recommendations
    # Exclude user's existing anime
    excluded_ids = current_user.favorited_anime_ids + current_user.watchlisted_anime_ids

    Anime.popular
         .where.not(id: excluded_ids)
         .limit(12)
         .to_a
  end
end
