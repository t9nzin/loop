class PagesController < ApplicationController
  def faq
     @faqs = YAML.load_file(Rails.root.join("config/faqs.yml")).map(&:symbolize_keys)
  end

  def landing
  end

  def home
    if user_signed_in?
      @watchlisted_animes = current_user.watchlisted_animes
      @watchlisted_anime_ids = current_user.watchlists.pluck(:anime_id).to_set
      @favorited_animes = current_user.favorited_animes
      @favorited_anime_ids = current_user.favorites.pluck(:anime_id).to_set
    else
      @watchlisted_animes = []
      @watchlisted_anime_ids = Set.new
      @favorited_animes = []
      @favorited_anime_ids = Set.new
    end
  end
end
