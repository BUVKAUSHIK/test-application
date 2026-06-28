class Persona < ApplicationRecord
  belongs_to :brand
  has_many :simulation_results, dependent: :destroy

  validates :name, presence: true
end
