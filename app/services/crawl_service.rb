require "nokogiri"

class CrawlService
  class CrawlError < StandardError; end

  MAX_REDIRECTS = 5
  TIMEOUT = 15

  def self.call(url)
    new(url).call
  end

  def initialize(url)
    @url = url
  end

  def call
    response = fetch_with_redirect_checks(@url)

    unless response.success?
      raise CrawlError, "Failed to fetch #{@url}: HTTP #{response.code}"
    end

    doc = Nokogiri::HTML(response.body)

    {
      page_title: extract_title(doc),
      meta_description: extract_meta_description(doc),
      headings: extract_headings(doc),
      body_text: extract_body_text(doc),
      schema_markup: extract_schema_markup(doc),
      crawled_at: Time.current
    }
  rescue UrlSafetyService::UnsafeUrlError => e
    raise CrawlError, "Unsafe URL: #{e.message}"
  rescue HTTParty::Error, SocketError, Timeout::Error, Errno::ECONNREFUSED => e
    raise CrawlError, "Failed to crawl #{@url}: #{e.message}"
  end

  private

  def fetch_with_redirect_checks(url, redirect_count = 0)
    UrlSafetyService.call!(url)

    response = HTTParty.get(url, timeout: TIMEOUT, follow_redirects: false, headers: {
      "User-Agent" => "Parsnipp-Mini/1.0 (GEO Audit Bot)"
    })

    if response.code >= 300 && response.code < 400 && response.headers["location"].present?
      raise CrawlError, "Too many redirects" if redirect_count >= MAX_REDIRECTS

      next_url = URI.join(url, response.headers["location"]).to_s
      return fetch_with_redirect_checks(next_url, redirect_count + 1)
    end

    response
  end

  def extract_title(doc)
    doc.at("title")&.text&.strip
  end

  def extract_meta_description(doc)
    doc.at('meta[name="description"]')&.[]("content")&.strip
  end

  def extract_headings(doc)
    {
      h1: doc.css("h1").map { |h| h.text.strip }.reject(&:blank?),
      h2: doc.css("h2").map { |h| h.text.strip }.reject(&:blank?),
      h3: doc.css("h3").map { |h| h.text.strip }.reject(&:blank?)
    }
  end

  def extract_body_text(doc)
    doc.css("script, style, nav, footer, header").remove
    text = doc.at("body")&.text
    text&.gsub(/\s+/, " ")&.strip&.truncate(10_000)
  end

  def extract_schema_markup(doc)
    scripts = doc.css('script[type="application/ld+json"]')
    scripts.map do |script|
      JSON.parse(script.text.strip)
    rescue JSON::ParserError
      nil
    end.compact
  end
end
