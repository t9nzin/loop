class RemoveRatingFromMovies < ActiveRecord::Migration[8.1]
  def change
    remove_column :movies, :rating, :float
  end
end
