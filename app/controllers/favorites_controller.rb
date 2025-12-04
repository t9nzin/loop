class FavoritesController < ApplicationController
  # before any of the defined actions, authenticate_user
  # ! signifies "this method will take action, not just return a value"
  before_action :authenticate_user!

  #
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
      # if its a regular HTML request
      # send user back to the previous page, with fallback as animes index 
      format.html { redirect_back(fallback_location: animes_path, notice: "Added to favorites") }
      # if its a turbo stream request
      format.turbo_stream
    end
  end

  def destroy
    @anime = Anime.find(params[:anime_id])
    @favorite = current_user.favorites.find_by(anime_id: params[:anime_id])
    # safe navigation operator
    # if favorite is not nil, call .destroy
    # if favorite is nil, return nil instead of raising an error
    @favorite&.destroy

    respond_to do |format|
      format.html { redirect_back(fallback_location: animes_path, notice: "Removed from favorites") }
      format.turbo_stream
    end
  end
end
