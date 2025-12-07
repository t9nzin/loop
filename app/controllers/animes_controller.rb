class AnimesController < ApplicationController
    before_action :set_anime, only: [ :show ]
    before_action :load_watchlisted_anime_ids, only: [ :index, :genre ]
    before_action :load_favorited_anime_ids, only: [ :index, :genre ]

    def index
        @query = params[:query]

        if @query.blank?
            @pagy, @animes = pagy(Anime.all, items: 20)
        else
            @pagy, @animes = pagy(Anime.search_title(@query), items: 20)
        end
    end

    def show
    end

    def genre
        @genre = params[:name]
        @pagy, @animes = pagy(Anime.with_genre(@genre), items: 20)
    end

    private
    def set_anime
        @anime = Anime.find(params[:id])
    end

    def load_watchlisted_anime_ids
        @watchlisted_anime_ids = user_signed_in? ? current_user.watchlists.pluck(:anime_id).to_set : Set.new
    end

    def load_favorited_anime_ids
        @favorited_anime_ids = user_signed_in? ? current_user.favorites.pluck(:anime_id).to_set : Set.new
    end
end
