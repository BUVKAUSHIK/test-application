class Recommendation < ApplicationRecord
  belongs_to :brand

  STATUSES = %w[pending implemented].freeze

  validates :status, inclusion: { in: STATUSES }
  scope :by_priority, -> { order(:priority) }
end
