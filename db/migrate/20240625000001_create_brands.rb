class CreateBrands < ActiveRecord::Migration[8.0]
  def change
    create_table :brands do |t|
      t.string :name, null: false
      t.string :url, null: false
      t.string :status, default: "pending"
      t.integer :geo_score, default: 0

      t.timestamps
    end
  end
end
