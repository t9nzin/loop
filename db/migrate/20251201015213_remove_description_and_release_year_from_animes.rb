class RemoveDescriptionAndReleaseYearFromAnimes < ActiveRecord::Migration[8.1]
  def change
    remove_column :animes, :description, :string
    remove_column :animes, :release_year, :integer
  end
end
