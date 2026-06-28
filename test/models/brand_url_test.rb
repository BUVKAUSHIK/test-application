require "test_helper"

class BrandUrlTest < ActiveSupport::TestCase
  setup do
    @brand = Brand.create!(name: "Acme", url: "https://acme.com", status: "pending")
    @brand.brand_urls.create!(
      address: "https://acme.com",
      url_type: "homepage",
      is_primary: true,
      crawl_status: "pending"
    )
  end

  test "normalizes address on save" do
    brand_url = @brand.brand_urls.build(address: "acme.com/pricing", url_type: "product")
    brand_url.save!
    assert_equal "https://acme.com/pricing", brand_url.address
  end

  test "rejects duplicate normalized address" do
    duplicate = @brand.brand_urls.build(address: "https://www.acme.com", url_type: "homepage")
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:address], "is already tracked for this brand"
  end

  test "alternate urls are marked skipped" do
    brand_url = @brand.brand_urls.create!(
      address: "https://linkedin.com/company/acme",
      url_type: "alternate"
    )
    assert_equal "skipped", brand_url.crawl_status
    assert_not brand_url.crawlable?
  end

  test "alternate cannot be primary" do
    brand_url = @brand.brand_urls.build(
      address: "https://linkedin.com/company/acme",
      url_type: "alternate",
      is_primary: true
    )
    assert_not brand_url.valid?
  end

  test "enforces max urls per brand" do
    existing = @brand.brand_urls.count
    (BrandUrl::MAX_PER_BRAND - existing).times do |i|
      @brand.brand_urls.create!(
        address: "https://acme.com/page-#{i}",
        url_type: "other"
      )
    end

    overflow = @brand.brand_urls.build(address: "https://acme.com/overflow", url_type: "other")
    assert_not overflow.valid?
    assert_includes overflow.errors[:base], "cannot exceed #{BrandUrl::MAX_PER_BRAND} URLs per brand"
  end

  test "destroying brand url nullifies audit fk but keeps audit" do
    brand_url = @brand.brand_urls.create!(address: "https://acme.com/pricing", url_type: "product")
    audit = @brand.brand_audits.create!(
      brand_url: brand_url,
      crawled_address: brand_url.address,
      page_title: "Pricing",
      crawled_at: Time.current
    )

    brand_url.destroy!
    audit.reload

    assert_nil audit.brand_url_id
    assert_equal "https://acme.com/pricing", audit.crawled_address
    assert audit.removed_url?
  end
end
