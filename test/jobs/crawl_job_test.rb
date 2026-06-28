require "test_helper"

class CrawlJobTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

  setup do
    @brand = Brand.create!(name: "Acme", url: "https://acme.com", status: "pending")
    @brand_url = @brand.brand_urls.create!(
      address: "https://acme.com",
      url_type: "homepage",
      is_primary: true,
      crawl_status: "pending"
    )
  end

  test "no-ops when brand url was deleted" do
    id = @brand_url.id
    @brand_url.destroy!

    assert_nothing_raised do
      CrawlJob.perform_now(id)
    end
  end

  test "no-ops for alternate urls" do
    alternate = @brand.brand_urls.create!(
      address: "https://linkedin.com/company/acme",
      url_type: "alternate",
      crawl_status: "skipped"
    )

    assert_nothing_raised do
      CrawlJob.perform_now(alternate.id)
    end

    assert_equal "skipped", alternate.reload.crawl_status
  end
end
