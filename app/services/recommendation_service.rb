class RecommendationService
  def self.call(brand_audit:, simulation_results: [])
    new(brand_audit: brand_audit, simulation_results: simulation_results).call
  end

  def initialize(brand_audit:, simulation_results: [])
    @audit = brand_audit
    @results = simulation_results
    @brand = brand_audit.brand
  end

  def call
    recommendations = []

    if @audit.schema_markup.blank? || @audit.schema_markup.empty?
      recommendations << build_recommendation(
        priority: 1,
        category: "structured_data",
        title: "Add JSON-LD structured data",
        description: "No schema markup was found on your site. Add JSON-LD structured data to help AI engines understand your content."
      )
    end

    if @audit.meta_description.blank?
      recommendations << build_recommendation(
        priority: 2,
        category: "meta",
        title: "Fix meta description",
        description: "Your page is missing a meta description. Add a compelling meta description to improve AI search visibility."
      )
    end

    avg_visibility = average_visibility_score
    if avg_visibility < 50
      recommendations << build_recommendation(
        priority: 3,
        category: "content",
        title: "Create FAQ content targeting AI queries",
        description: "Your brand has low visibility in AI responses (score: #{avg_visibility}). Create FAQ content that answers common questions AI users ask."
      )
    end

    if @results.any? { |r| r.sentiment == "negative" }
      recommendations << build_recommendation(
        priority: 4,
        category: "reputation",
        title: "Address negative brand signals",
        description: "AI simulations detected negative sentiment about your brand. Address customer concerns and improve online reputation."
      )
    end

    if @results.any? && @results.none?(&:cited)
      recommendations << build_recommendation(
        priority: 5,
        category: "presence",
        title: "Build presence on Reddit and review sites",
        description: "Your brand is not being cited in AI recommendations. Build presence on Reddit, review sites, and community forums."
      )
    end

    recommendations.each(&:save!)
    recommendations
  end

  private

  def build_recommendation(attrs)
    @brand.recommendations.build(attrs.merge(status: "pending"))
  end

  def average_visibility_score
    return 0 if @results.empty?

    (@results.sum(&:visibility_score).to_f / @results.size).round
  end
end
