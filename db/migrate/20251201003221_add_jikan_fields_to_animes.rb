class AddJikanFieldsToAnimes < ActiveRecord::Migration[8.1]
  def change
    add_column :animes, :mal_id, :integer
    add_index :animes, :mal_id, unique: true
    add_column :animes, :synopsis, :text
    add_column :animes, :score, :decimal
    add_column :animes, :episodes, :integer
    add_column :animes, :status, :string
    add_column :animes, :aired_from, :date
    add_column :animes, :genres, :text
  end
end
