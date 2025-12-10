class Favorite < ApplicationRecord
  belongs_to :user
  belongs_to :anime

  after_commit :schedule_recommendation_update, on: [ :create, :destroy ]

  private

  def schedule_recommendation_update
    # # Debounce: Only schedule if last update was > 1 hour ago
    # last_update = user.recommendations.maximum(:computed_at)

    # if last_update.nil? || last_update < 1.hour.ago
    #   GenerateRecommendationsJob.perform_later(user.id)
    # end
    # temporarily disable debounce for testing
    GenerateRecommendationsJob.perform_later(user.id)
  end
end
