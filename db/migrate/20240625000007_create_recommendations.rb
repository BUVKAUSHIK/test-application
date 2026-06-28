class CreateRecommendations < ActiveRecord::Migration[8.0]
  def change
    create_table :recommendations do |t|
      t.references :brand, null: false, foreign_key: true
      t.integer :priority
      t.string :category
      t.string :title
      t.text :description
      t.string :status, default: "pending"

      t.timestamps
    end
  end
end
