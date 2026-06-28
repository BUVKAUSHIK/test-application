class SimulationResult < ApplicationRecord
  belongs_to :simulation_job
  belongs_to :persona
  belongs_to :topic

  SENTIMENTS = %w[positive neutral negative].freeze
end
