class CreateRecommendations < ActiveRecord::Migration[8.1]
  def change
    create_table :recommendations do |t|
      t.references :user, null: false, foreign_key: true, index: true
      t.references :anime, null: false, foreign_key: true
      t.decimal :score, precision: 10, scale: 6, null: false
      t.integer :rank, null: false
      t.jsonb :score_breakdown, default: {}
      t.datetime :computed_at, null: false

      t.timestamps
    end

    # Compound index for fast retrieval of top recommendations per user
    add_index :recommendations, [ :user_id, :rank ], unique: true
    add_index :recommendations, [ :user_id, :score ], order: { score: :desc }
    add_index :recommendations, :computed_at

    # Prevent duplicate anime recommendations for same user
    add_index :recommendations, [ :user_id, :anime_id ], unique: true
  end
end
