class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :confirmable

  has_many :reviews, dependent: :destroy
  # has_many association automatically creates several methods on the user model
  # including: watchlists - returns a collection of all watchlist records for that user
  # watchlists.create - creates a new watchlist record
  # watchlists.build - builds a new watchlist record (in memoiry, doesnt save to db yet)
  has_many :watchlists, dependent: :destroy
  has_many :watchlisted_animes, through: :watchlists, source: :anime
  has_many :favorites, dependent: :destroy
  has_many :favorited_animes, through: :favorites, source: :anime

  after_create :seed_watchlist_and_favorites

  # Specify MAL IDs for seed animes
  # First 4 = Watchlist, Last 4 = Favorites
  SEED_ANIME_MAL_IDS = [
    52991,  # Sousou no Frieren
    5114,   # Fullmetal Alchemist: Brotherhood
    9253,   # Steins;Gate
    11061,  # Hunter x Hunter (2011)
    38524,  # Attack on Titan Season 3 Part 2
    9969,   # Gintama'
    41467,  # Bleach: Thousand-Year Blood War
    40748   # Jujutsu Kaisen Season 2
  ]

  private

  def seed_watchlist_and_favorites
    # Get animes by MAL IDs
    seed_animes = Anime.where(mal_id: SEED_ANIME_MAL_IDS).to_a

    # If we don't have enough animes, just use what we have
    return if seed_animes.empty?

    # Add first 4 to watchlist
    seed_animes.take(4).each do |anime|
      watchlists.create(anime: anime)
    end

    # Add last 4 to favorites (or overlap if less than 8 animes)
    seed_animes.last(4).each do |anime|
      favorites.create(anime: anime)
    end
  rescue => e
    # Fail silently if seeding fails (e.g., no animes in database yet)
    Rails.logger.error("Failed to seed watchlist/favorites for user #{id}: #{e.message}")
  end
end
