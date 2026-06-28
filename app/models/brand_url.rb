class BrandUrl < ApplicationRecord
  WEB_URL_TYPES = %w[homepage product blog other].freeze
  URL_TYPES = (WEB_URL_TYPES + %w[alternate]).freeze
  CRAWL_STATUSES = %w[pending crawling complete failed skipped].freeze
  MAX_PER_BRAND = 10

  belongs_to :brand
  has_many :brand_audits, dependent: :nullify

  validates :address, presence: true, length: { maximum: UrlNormalizer::MAX_LENGTH }
  validates :url_type, inclusion: { in: URL_TYPES }
  validates :crawl_status, inclusion: { in: CRAWL_STATUSES }
  validates :address, uniqueness: { scope: :brand_id, message: "is already tracked for this brand" }
  validate :address_must_be_valid_url
  validate :address_must_be_safe
  validate :brand_url_limit, on: :create
  validate :primary_must_be_web_url
  validate :alternate_cannot_be_primary

  before_validation :normalize_address_value
  before_validation :set_skipped_status_for_alternate, on: :create

  scope :web_urls, -> { where(url_type: WEB_URL_TYPES) }
  scope :ordered, -> { order(is_primary: :desc, created_at: :asc) }

  def web_url?
    WEB_URL_TYPES.include?(url_type)
  end

  def alternate?
    url_type == "alternate"
  end

  def crawlable?
    web_url?
  end

  def latest_audit
    brand_audits.order(crawled_at: :desc).first
  end

  private

  def normalize_address_value
    return if address.blank?

    normalized = UrlNormalizer.call(address)
    if normalized.nil?
      errors.add(:address, "is not a valid URL")
      return
    end

    self.address = normalized
  end

  def address_must_be_valid_url
    return if address.blank?

    uri = URI.parse(address)
    errors.add(:address, "must use http or https") unless %w[http https].include?(uri.scheme)
  rescue URI::InvalidURIError
    errors.add(:address, "is not a valid URL")
  end

  def address_must_be_safe
    return if address.blank? || errors[:address].any?

    UrlSafetyService.call!(address)
  rescue UrlSafetyService::UnsafeUrlError => e
    errors.add(:address, e.message)
  end

  def brand_url_limit
    return unless brand

    if brand.brand_urls.count >= MAX_PER_BRAND
      errors.add(:base, "cannot exceed #{MAX_PER_BRAND} URLs per brand")
    end
  end

  def primary_must_be_web_url
    return unless is_primary?

    unless web_url?
      errors.add(:is_primary, "must be a web page URL (homepage, product, blog, or other)")
    end
  end

  def alternate_cannot_be_primary
    return unless is_primary? && alternate?

    errors.add(:is_primary, "cannot be set on alternate URLs")
  end

  def set_skipped_status_for_alternate
    self.crawl_status = "skipped" if alternate?
  end
end
