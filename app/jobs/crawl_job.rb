class CrawlJob < ApplicationJob
  queue_as :default

  def perform(brand_url_id)
    brand_url = BrandUrl.find_by(id: brand_url_id)
    return unless brand_url
    return unless brand_url.crawlable?

    brand = brand_url.brand
    brand_url.update!(crawl_status: "crawling", last_error: nil)
    update_brand_status(brand, "crawling") if brand_url.is_primary?

    audit_data = CrawlService.call(brand_url.address)

    audit = brand.brand_audits.create!(
      audit_data.merge(
        brand_url_id: brand_url.id,
        crawled_address: brand_url.address
      )
    )

    brand_url.update!(crawl_status: "complete", last_error: nil)

    if brand_url.is_primary?
      brand.update!(status: "audited")
      generate_recommendations(brand, audit)
      broadcast_audit_status(brand)
      broadcast_recommendations(brand)
    end

    broadcast_url_list(brand)
  rescue CrawlService::CrawlError => e
    handle_failure(brand_url, e.message) if brand_url
  end

  private

  def update_brand_status(brand, status)
    brand.update!(status: status)
  end

  def generate_recommendations(brand, audit)
    simulation_results = brand.latest_simulation_job&.simulation_results || []
    RecommendationService.call(brand_audit: audit, simulation_results: simulation_results)
  end

  def handle_failure(brand_url, message)
    brand = brand_url.brand
    brand_url.update!(crawl_status: "failed", last_error: message)
    brand.update!(status: "failed") if brand_url.is_primary?

    Rails.logger.error("CrawlJob failed for brand_url #{brand_url.id}: #{message}")

    broadcast_url_list(brand)
    if brand_url.is_primary?
      broadcast_audit_status(brand, error: message)
    end
  end

  def broadcast_url_list(brand)
    Turbo::StreamsChannel.broadcast_replace_to(
      "brand_#{brand.id}_urls",
      target: "url_list",
      partial: "brand_urls/list",
      locals: { brand: brand }
    )

    Turbo::StreamsChannel.broadcast_replace_to(
      "brand_#{brand.id}_urls",
      target: "audit_history",
      partial: "brand_urls/audit_history",
      locals: { brand: brand }
    )
  end

  def broadcast_audit_status(brand, error: nil)
    Turbo::StreamsChannel.broadcast_replace_to(
      "brand_#{brand.id}_audit",
      target: "audit_status",
      partial: "brands/audit_status",
      locals: { brand: brand, error: error }
    )
  end

  def broadcast_recommendations(brand)
    Turbo::StreamsChannel.broadcast_replace_to(
      "brand_#{brand.id}_audit",
      target: "recommendations",
      partial: "brands/recommendations",
      locals: { brand: brand, recommendations: brand.recommendations.by_priority }
    )
  end
end
