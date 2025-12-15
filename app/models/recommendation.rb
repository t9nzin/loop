class Recommendation < ApplicationRecord
  belongs_to :user
  belongs_to :anime

  # Ensure score_breakdown values are stored as floats
  attribute :score_breakdown, :jsonb, default: {}

  validates :score, presence: true, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }
  validates :rank, presence: true, numericality: { greater_than: 0 }
  validates :computed_at, presence: true

  # Scope for fetching top N recommendations
  scope :top, ->(limit = 10) { order(:rank).limit(limit) }
  scope :fresh, -> { where("computed_at > ?", 24.hours.ago) }
  scope :stale, -> { where("computed_at <= ?", 24.hours.ago) }

  # Check if recommendations are fresh
  def self.fresh_for_user?(user)
    user.recommendations.fresh.exists?
  end
end
