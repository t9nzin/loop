class Review < ApplicationRecord
  belongs_to :anime
  belongs_to :user

  # enforces rules on your model so that invalid data cannot be saved to the db
  validates :anime, presence: true
  validates :user, presence: true
  validates :rating, presence: true, numericality: { greater_than_or_equal_to: 1, less_than_or_equal_to: 5 }
end
