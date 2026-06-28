class CreatePersonas < ActiveRecord::Migration[8.0]
  def change
    create_table :personas do |t|
      t.references :brand, null: false, foreign_key: true
      t.string :name
      t.text :description
      t.string :age_range
      t.text :interests

      t.timestamps
    end
  end
end
