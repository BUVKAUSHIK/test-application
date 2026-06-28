class SimulationJob < ApplicationRecord
  belongs_to :brand
  has_many :simulation_results, dependent: :destroy

  STATUSES = %w[pending running complete failed].freeze

  validates :status, inclusion: { in: STATUSES }
end
