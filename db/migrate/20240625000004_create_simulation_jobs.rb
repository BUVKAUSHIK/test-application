class CreateSimulationJobs < ActiveRecord::Migration[8.0]
  def change
    create_table :simulation_jobs do |t|
      t.references :brand, null: false, foreign_key: true
      t.string :status, default: "pending"
      t.datetime :started_at
      t.datetime :completed_at
      t.integer :geo_score, default: 0

      t.timestamps
    end
  end
end
