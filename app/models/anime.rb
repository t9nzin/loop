class Anime < ApplicationRecord
    has_many :reviews, dependent: :destroy
    has_many :watchlists, dependent: :destroy
    has_many :favorites, dependent: :destroy
    has_many :users, through: :watchlists
    has_many :recommendations, dependent: :destroy

    # Active Storage attachment for cover image
    has_one_attached :cover_image

    before_save :set_primary_genre

    # rails "skinny controllers, fat models" principle
    # keep all business, validation, and query logic in the model


    # filter by genre
    # scope = a predefined query you attach to a model so you can reuse it cleanly
    # -> saves a db query in your model
    # -> lets you call that query like a method
    # -> keeps controllers clean

    # ex: w/o scope: @animes = Anime.where(genre: "Action").order(:title)
    # w/ a scope: scope :action, -> { where(genre: "Action").order(:title)}
    # then in controller or views, write @animes = Anime.action
    scope :with_genre, ->(genre) {
        where(genre: genre) if genre.present?
    }

    # search by title (case-insensitive)
    scope :search_title, ->(query) {
        where("title ILIKE ?", "%#{query}%") if query.present?
    }

    # popular anime scope for cold start recommendations
    scope :popular, -> {
        where("score IS NOT NULL")
            .order(score: :desc)
    }

    # by genre with score threshold
    scope :quality_with_genre, ->(genre, min_score = 7.0) {
        where(genre: genre)
            .where("score >= ?", min_score)
            .order(score: :desc)
    }

    private

    def set_primary_genre
        if genres.present? && genres.is_a?(String)
            self.genre = genres.split(",").first.strip
        end
    end
end
