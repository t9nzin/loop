class BulkGenerateRecommendationsJob < ApplicationJob
  queue_as :low_priority

  def perform
    # Refresh recommendations for all users in batches
    User.find_each(batch_size: 50) do |user|
      GenerateRecommendationsJob.perform_later(user.id)
    end

    Rails.logger.info "Queued recommendation generation for all users"
  end
end
