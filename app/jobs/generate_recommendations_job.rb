class GenerateRecommendationsJob < ApplicationJob
  queue_as :default

  # Retry with exponential backoff for transient failures
  retry_on ActiveRecord::QueryAborted, wait: :exponentially_longer, attempts: 3

  def perform(user_id)
    user = User.find(user_id)

    Rails.logger.info "Generating recommendations for user #{user.id}"

    engine = RecommendationEngine.new(user)
    engine.generate_recommendations

    Rails.logger.info "Successfully generated recommendations for user #{user.id}"
  rescue StandardError => e
    Rails.logger.error "Failed to generate recommendations for user #{user_id}: #{e.message}"
    raise  # Re-raise to trigger retry logic
  end
end
