class RenameMoviesToAnimes < ActiveRecord::Migration[8.0]
  def change
    rename_table :movies, :animes
    rename_column :reviews, :movie_id, :anime_id
  end
end
