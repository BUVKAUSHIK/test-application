class BackfillBrandUrls < ActiveRecord::Migration[8.1]
  class Brand < ApplicationRecord
    self.table_name = "brands"
  end

  class BrandUrl < ApplicationRecord
    self.table_name = "brand_urls"
  end

  class BrandAudit < ApplicationRecord
    self.table_name = "brand_audits"
  end

  def up
    Brand.find_each do |brand|
      brand_url = BrandUrl.find_or_create_by!(brand_id: brand.id, address: brand.url) do |bu|
        bu.url_type = "homepage"
        bu.is_primary = true
        bu.crawl_status = map_brand_status(brand.status)
      end

      BrandAudit.where(brand_id: brand.id, brand_url_id: nil).find_each do |audit|
        audit.update_columns(
          brand_url_id: brand_url.id,
          crawled_address: brand.url
        )
      end
    end
  end

  def down
    BrandAudit.update_all(brand_url_id: nil, crawled_address: nil)
    BrandUrl.delete_all
  end

  private

  def map_brand_status(status)
    case status
    when "audited" then "complete"
    when "crawling" then "crawling"
    when "failed" then "failed"
    else "pending"
    end
  end
end
