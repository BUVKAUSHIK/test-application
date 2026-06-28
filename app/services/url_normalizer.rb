require "uri"

class UrlNormalizer
  MAX_LENGTH = 2048

  def self.call(address)
    new(address).call
  end

  def initialize(address)
    @address = address.to_s.strip
  end

  def call
    return nil if @address.blank?
    return nil if @address.length > MAX_LENGTH

    normalized = @address
    normalized = "https://#{normalized}" unless normalized.match?(%r{\A[a-z][a-z0-9+\-.]*://}i)
    normalized = normalized.sub(%r{\Ahttp://}i, "https://")

    uri = URI.parse(normalized)
    return nil unless uri.host.present?
    return nil unless %w[http https].include?(uri.scheme&.downcase)

    uri.scheme = "https"
    uri.host = strip_www(uri.host.downcase)
    uri.path = normalize_path(uri.path)

    uri.to_s
  rescue URI::InvalidURIError
    nil
  end

  private

  def strip_www(host)
    host.sub(/\Awww\./i, "")
  end

  def normalize_path(path)
    return "" if path.blank? || path == "/"

    path.chomp("/")
  end
end
