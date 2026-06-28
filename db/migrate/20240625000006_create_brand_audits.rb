class CreateBrandAudits < ActiveRecord::Migration[8.0]
  def change
    create_table :brand_audits do |t|
      t.references :brand, null: false, foreign_key: true
      t.string :page_title
      t.text :meta_description
      t.jsonb :headings, default: {}
      t.text :body_text
      t.jsonb :schema_markup, default: []
      t.datetime :crawled_at

      t.timestamps
    end
  end
end
