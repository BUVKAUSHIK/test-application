class CreateBrandUrls < ActiveRecord::Migration[8.1]
  def change
    create_table :brand_urls do |t|
      t.references :brand, null: false, foreign_key: true
      t.string :address, null: false
      t.string :label
      t.string :url_type, null: false, default: "other"
      t.boolean :is_primary, null: false, default: false
      t.string :crawl_status, null: false, default: "pending"
      t.text :last_error

      t.timestamps
    end

    add_index :brand_urls, [:brand_id, :address], unique: true
    add_index :brand_urls, :brand_id, unique: true, where: "is_primary = true",
              name: "index_brand_urls_primary_per_brand"

    add_reference :brand_audits, :brand_url, foreign_key: { on_delete: :nullify }
    add_column :brand_audits, :crawled_address, :string
  end
end
