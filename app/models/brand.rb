class Brand < ApplicationRecord
  has_many :personas, dependent: :destroy
  has_many :topics, dependent: :destroy
  has_many :simulation_jobs, dependent: :destroy
  has_many :brand_audits, dependent: :destroy
  has_many :recommendations, dependent: :destroy
  has_many :brand_urls, dependent: :destroy
  has_one :primary_brand_url, -> { where(is_primary: true) }, class_name: "BrandUrl"

  validates :name, presence: true
  validates :url, presence: true

  before_validation :normalize_brand_url

  def primary_url
    primary_brand_url
  end

  def latest_audit
    primary = primary_url
    if primary
      brand_audits.where(brand_url_id: primary.id).order(crawled_at: :desc).first ||
        brand_audits.order(crawled_at: :desc).first
    else
      brand_audits.order(crawled_at: :desc).first
    end
  end

  def audit_history
    brand_audits.order(crawled_at: :desc)
  end

  def latest_simulation_job
    simulation_jobs.order(created_at: :desc).first
  end

  private

  def normalize_brand_url
    return if url.blank?

    normalized = UrlNormalizer.call(url)
    self.url = normalized if normalized
  end
end
