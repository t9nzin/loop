class Review < ApplicationRecord
  belongs_to :anime
  belongs_to :user

  # enforces rules on your model so that invalid data cannot be saved to the db
  validates :anime, presence: true
  validates :user, presence: true
  validates :rating, presence: true, numericality: { greater_than_or_equal_to: 1, less_than_or_equal_to: 5 }

  after_commit :schedule_recommendation_update, on: [ :create, :update, :destroy ]

  private

  def schedule_recommendation_update
    # # Debounce: Only schedule if last update was > 1 hour ago
    # last_update = user.recommendations.maximum(:computed_at)

    # if last_update.nil? || last_update < 1.hour.ago
    #   GenerateRecommendationsJob.perform_later(user.id)
    # end
    GenerateRecommendationsJob.perform_later(user.id)
  end
end
