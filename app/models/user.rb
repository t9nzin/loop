class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :confirmable

  has_many :reviews, dependent: :destroy
  has_many :watchlists, dependent: :destroy
  has_many :watchlisted_animes, through: :watchlists, source: :anime
  has_many :favorites, dependent: :destroy
  has_many :favorited_animes, through: :favorites, source: :anime
  has_many :recommendations, dependent: :destroy
  has_many :recommended_animes, through: :recommendations, source: :anime

  after_create :seed_watchlist_and_favorites
  after_create :schedule_initial_recommendations

  # populate watchlist / favorites with seeds
  SEED_ANIME_MAL_IDS = [
    52991,
    5114,
    9253,
    11061,
    38524,
    9969,
    41467,
    40748
  ]

  private

  def seed_watchlist_and_favorites
    # get animes by MAL IDs
    seed_animes = Anime.where(mal_id: SEED_ANIME_MAL_IDS).to_a

    # if we don't have enough animes, just use what we have
    return if seed_animes.empty?

    # add first 4 to watchlist
    seed_animes.take(4).each do |anime|
      watchlists.create(anime: anime)
    end

    # add last 4 to favorites (or overlap if less than 8 animes)
    seed_animes.last(4).each do |anime|
      favorites.create(anime: anime)
    end
  rescue => e
    Rails.logger.error("Failed to seed watchlist/favorites for user #{id}: #{e.message}")
  end

  def schedule_initial_recommendations
    # Schedule job to run after seeding completes
    # Delay by 10 seconds to allow seeding to finish
    GenerateRecommendationsJob.set(wait: 10.seconds).perform_later(id)
  end
end
