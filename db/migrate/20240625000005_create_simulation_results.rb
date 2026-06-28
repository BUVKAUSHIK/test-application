class CreateSimulationResults < ActiveRecord::Migration[8.0]
  def change
    create_table :simulation_results do |t|
      t.references :simulation_job, null: false, foreign_key: true
      t.references :persona, null: false, foreign_key: true
      t.references :topic, null: false, foreign_key: true
      t.string :llm_provider, default: "groq"
      t.jsonb :conversation, default: []
      t.text :final_response
      t.integer :visibility_score, default: 0
      t.string :sentiment, default: "neutral"
      t.boolean :cited, default: false
      t.integer :mention_count, default: 0

      t.timestamps
    end
  end
end
