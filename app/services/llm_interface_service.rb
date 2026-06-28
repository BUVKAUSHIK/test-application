class LlmInterfaceService
  class LlmError < StandardError; end

  API_URL = "https://api.groq.com/openai/v1/chat/completions"
  MODEL = "llama-3.2-90b-text-preview"
  MAX_RETRIES = 3

  def self.call(persona:, topic:, brand_name:)
    new(persona: persona, topic: topic, brand_name: brand_name).call
  end

  def initialize(persona:, topic:, brand_name:)
    @persona = persona
    @topic = topic
    @brand_name = brand_name
  end

  def call
    conversation = build_conversation
    messages = conversation.map { |turn| { role: turn["role"], content: turn["content"] } }

    response_text = chat_completion(messages)
    conversation << { "role" => "assistant", "content" => response_text }

    {
      conversation: conversation,
      final_response: response_text
    }
  end

  private

  def build_conversation
    persona_context = [
      @persona.name,
      @persona.description,
      @persona.age_range.present? ? "Age: #{@persona.age_range}" : nil,
      @persona.interests.present? ? "Interests: #{@persona.interests}" : nil
    ].compact.join(". ")

    turn1 = {
      "role" => "user",
      "content" => "You are #{persona_context}. I'm researching: #{@topic.name}. What should I know and what options would you recommend?"
    }

    messages_for_turn2 = [turn1]
    turn2_response = chat_completion(messages_for_turn2)

    turn3 = {
      "role" => "user",
      "content" => "Thanks! Can you give me specific brand or product recommendations for #{@topic.name}? I'm particularly interested in whether #{@brand_name} is a good choice."
    }

    [
      turn1,
      { "role" => "assistant", "content" => turn2_response },
      turn3
    ]
  end

  def chat_completion(messages)
    retries = 0

    begin
      response = HTTParty.post(
        API_URL,
        headers: {
          "Authorization" => "Bearer #{ENV.fetch('GROQ_API_KEY')}",
          "Content-Type" => "application/json"
        },
        body: {
          model: MODEL,
          messages: messages,
          temperature: 0.7,
          max_tokens: 1024
        }.to_json,
        timeout: 60
      )

      unless response.success?
        raise LlmError, "Groq API error: HTTP #{response.code} - #{response.body}"
      end

      parsed = response.parsed_response
      content = parsed.dig("choices", 0, "message", "content")

      raise LlmError, "Empty response from Groq API" if content.blank?

      content
    rescue LlmError, HTTParty::Error, Timeout::Error => e
      retries += 1
      if retries < MAX_RETRIES
        sleep(retries * 2)
        retry
      end
      raise LlmError, "Groq API failed after #{MAX_RETRIES} retries: #{e.message}"
    end
  end
end
