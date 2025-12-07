class FavoritesController < ApplicationController
  before_action :authenticate_user!

  def create
    @anime = Anime.find(params[:anime_id])
    # rails association method that creates a new associated
    # object without saving it to the database yet
    # anime_id -> set to @anime.id
    # saving a new favorite anime 
    @favorite = current_user.favorites.build(anime: @anime)
    @favorite.save

    # handles different response formats based on
    # how the request was made
    respond_to do |format|
      format.html { redirect_back(fallback_location: animes_path, notice: "Added to favorites") }
      format.turbo_stream
    end
  end

  def destroy
    @anime = Anime.find(params[:anime_id])
    @favorite = current_user.favorites.find_by(anime_id: params[:anime_id])
    @favorite&.destroy

    respond_to do |format|
      format.html { redirect_back(fallback_location: animes_path, notice: "Removed from favorites") }
      format.turbo_stream
    end
  end
end
