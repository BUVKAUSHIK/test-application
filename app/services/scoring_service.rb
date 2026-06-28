class ScoringService
  POSITIVE_WORDS = %w[recommended best great top excellent outstanding superior leading preferred].freeze
  NEGATIVE_WORDS = %w[avoid poor bad worst terrible disappointing lacking inferior].freeze
  RECOMMENDATION_WORDS = %w[recommend highly suggest choose go with best option top pick].freeze

  def self.call(simulation_result:, brand_name:)
    new(simulation_result: simulation_result, brand_name: brand_name).call
  end

  def initialize(simulation_result:, brand_name:)
    @result = simulation_result
    @brand_name = brand_name
    @text = simulation_result.final_response.to_s.downcase
    @brand_lower = brand_name.downcase
  end

  def call
  mention_count = @text.scan(/\b#{Regexp.escape(@brand_lower)}\b/i).size
    mentioned = mention_count.positive?

    sentiment = detect_sentiment(mentioned)
    cited = detect_cited(sentiment)
    visibility_score = calculate_visibility_score(mentioned, sentiment, cited)

    {
      mention_count: mention_count,
      sentiment: sentiment,
      cited: cited,
      visibility_score: visibility_score
    }
  end

  private

  def detect_sentiment(mentioned)
    return "neutral" unless mentioned

    if POSITIVE_WORDS.any? { |word| @text.include?(word) }
      "positive"
    elsif NEGATIVE_WORDS.any? { |word| @text.include?(word) }
      "negative"
    else
      "neutral"
    end
  end

  def detect_cited(sentiment)
    return false unless @text.include?(@brand_lower)

    RECOMMENDATION_WORDS.any? { |word| @text.include?(word) } || sentiment == "positive"
  end

  def calculate_visibility_score(mentioned, sentiment, cited)
    return 0 unless mentioned
    return 100 if cited
    return 75 if sentiment == "positive"
    return 25 if sentiment == "negative"

    50
  end
end
