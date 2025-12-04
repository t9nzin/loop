class WatchlistsController < ApplicationController
  before_action :authenticate_user!

  def create
    @anime = Anime.find(params[:anime_id])
    @watchlist = current_user.watchlists.build(anime: @anime)
    @watchlist.save

    respond_to do |format|
      format.html { redirect_back(fallback_location: animes_path, notice: "Added to watchlist") }
      format.turbo_stream
    end
  end

  def destroy
    @anime = Anime.find(params[:anime_id])
    @watchlist = current_user.watchlists.find_by(anime_id: params[:anime_id])
    @watchlist&.destroy

    respond_to do |format|
      format.html { redirect_back(fallback_location: animes_path, notice: "Removed from watchlist") }
      format.turbo_stream
    end
  end
end
