class PagesController < ApplicationController
  def faq
     @faqs = YAML.load_file(Rails.root.join("config/faqs.yml")).map(&:symbolize_keys)
  end

  def landing
  end

  def home
    if user_signed_in?
      # Load animes in a single query (through association)
      @watchlisted_animes = current_user.watchlisted_animes.to_a
      @favorited_animes = current_user.favorited_animes.to_a

      # Extract IDs from already-loaded objects (no additional queries)
      @watchlisted_anime_ids = @watchlisted_animes.map(&:id).to_set
      @favorited_anime_ids = @favorited_animes.map(&:id).to_set
    else
      @watchlisted_animes = []
      @watchlisted_anime_ids = Set.new
      @favorited_animes = []
      @favorited_anime_ids = Set.new
    end
  end
end
