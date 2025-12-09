class AddRecommendationIndexes < ActiveRecord::Migration[8.1]
  def change
    # Optimize genre-based queries
    add_index :animes, :genre
    add_index :animes, :score

    # Optimize collaborative filtering queries
    add_index :favorites, :created_at
    add_index :watchlists, :created_at
    add_index :reviews, [ :user_id, :rating ]
    add_index :reviews, :created_at
  end
end
