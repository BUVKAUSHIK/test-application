class RunSimulationJob < ApplicationJob
  queue_as :default

  def perform(simulation_job_id)
    job = ::SimulationJob.find(simulation_job_id)
    brand = job.brand

    job.update!(status: "running", started_at: Time.current)
    broadcast_simulation_status(job)

    personas = brand.personas
    topics = brand.topics

    personas.each do |persona|
      topics.each do |topic|
        process_combination(job, brand, persona, topic)
      end
    end

    geo_score = calculate_geo_score(job)
    job.update!(status: "complete", completed_at: Time.current, geo_score: geo_score)
    brand.update!(geo_score: geo_score)

    broadcast_simulation_status(job)
    broadcast_geo_score(brand, geo_score)

    audit = brand.latest_audit
    if audit
      RecommendationService.call(
        brand_audit: audit,
        simulation_results: job.simulation_results.to_a
      )
      Turbo::StreamsChannel.broadcast_replace_to(
        "brand_#{brand.id}_audit",
        target: "recommendations",
        partial: "brands/recommendations",
        locals: { brand: brand, recommendations: brand.recommendations.by_priority }
      )
    end
  rescue StandardError => e
    job.update!(status: "failed", completed_at: Time.current)
    broadcast_simulation_status(job)
    Rails.logger.error("SimulationJob failed: #{e.message}")
    raise
  end

  private

  def process_combination(job, brand, persona, topic)
    llm_result = LlmInterfaceService.call(
      persona: persona,
      topic: topic,
      brand_name: brand.name
    )

    result = job.simulation_results.create!(
      persona: persona,
      topic: topic,
      conversation: llm_result[:conversation],
      final_response: llm_result[:final_response]
    )

    scores = ScoringService.call(simulation_result: result, brand_name: brand.name)
    result.update!(scores)

    Turbo::StreamsChannel.broadcast_append_to(
      "simulation_#{job.id}_results",
      target: "simulation_results",
      partial: "simulations/result",
      locals: { result: result }
    )

    Turbo::StreamsChannel.broadcast_replace_to(
      "simulation_#{job.id}_score",
      target: "simulation_geo_score",
      partial: "simulations/geo_score",
      locals: { job: job.reload }
    )
  rescue LlmInterfaceService::LlmError => e
    Rails.logger.error("LLM error for persona #{persona.id}, topic #{topic.id}: #{e.message}")
    result = job.simulation_results.create!(
      persona: persona,
      topic: topic,
      conversation: [{ "role" => "system", "content" => "Error: #{e.message}" }],
      final_response: "Simulation failed: #{e.message}",
      visibility_score: 0,
      sentiment: "neutral",
      cited: false,
      mention_count: 0
    )

    Turbo::StreamsChannel.broadcast_append_to(
      "simulation_#{job.id}_results",
      target: "simulation_results",
      partial: "simulations/result",
      locals: { result: result }
    )
  end

  def calculate_geo_score(job)
    results = job.simulation_results
    return 0 if results.empty?

    (results.average(:visibility_score) || 0).round
  end

  def broadcast_simulation_status(job)
    Turbo::StreamsChannel.broadcast_replace_to(
      "brand_#{job.brand_id}_simulation",
      target: "simulation_status",
      partial: "brands/simulation_status",
      locals: { brand: job.brand, simulation_job: job }
    )
  end

  def broadcast_geo_score(brand, geo_score)
    Turbo::StreamsChannel.broadcast_replace_to(
      "brand_#{brand.id}_score",
      target: "geo_score",
      partial: "brands/geo_score",
      locals: { brand: brand, geo_score: geo_score }
    )
  end
end
