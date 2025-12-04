class AnimesController < ApplicationController
    before_action :set_anime, only: [ :show ]
    before_action :load_watchlisted_anime_ids, only: [ :index, :genre ]
    before_action :load_favorited_anime_ids, only: [ :index, :genre ]

    def index
        # get search query from URL params
        @query = params[:query] # gets "query=naruto" for ex

        # if no search query, just visiting /animes
        if @query.blank?
            # get all anime records from db, and paginate the results, showing 20 items per page
            @pagy, @animes = pagy(Anime.all, items: 20)
        else
            # if there is a search query, call model method to search anime by title
            # then paginate the search results, 20 per page
            @pagy, @animes = pagy(Anime.search_title(@query), items: 20)
        end
    end

    def show
    end

    # controller doesn't care for how the filtering/searching works internally
    # it just calls a method on the model, keep controller focused on routing,
    # params, and rendering
    def genre
        @genre = params[:name] # gets "genre=name"
        @pagy, @animes = pagy(Anime.with_genre(@genre), items: 20)
    end

    # point of this is to keep code DRY, if we later add more actions that need
    # to load an anime by ID like edit, update, or destroy, we'd have to repeat the
    # same line
    private
    def set_anime
        @anime = Anime.find(params[:id])
    end

    def load_watchlisted_anime_ids
        # get all watchlist records for current user, then extract just the anime_id col from all watchlists
        @watchlisted_anime_ids = user_signed_in? ? current_user.watchlists.pluck(:anime_id).to_set : Set.new
    end

    def load_favorited_anime_ids
        @favorited_anime_ids = user_signed_in? ? current_user.favorites.pluck(:anime_id).to_set : Set.new
    end
end
