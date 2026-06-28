class BrandAudit < ApplicationRecord
  belongs_to :brand
  belongs_to :brand_url, optional: true

  def display_address
    crawled_address.presence || brand_url&.address
  end

  def removed_url?
    brand_url_id.nil? && crawled_address.present?
  end

  def active_url?
    brand_url_id.present?
  end
end
