require "ipaddr"
require "resolv"
require "uri"

class UrlSafetyService
  class UnsafeUrlError < StandardError; end

  BLOCKED_HOSTNAMES = %w[localhost].freeze

  def self.call!(url)
    new(url).call!
  end

  def initialize(url)
    @url = url
  end

  def call!
    uri = parse_uri!(@url)
    host = uri.host
    raise UnsafeUrlError, "URL host is required" if host.blank?

    if BLOCKED_HOSTNAMES.include?(host.downcase)
      raise UnsafeUrlError, "URL host is not allowed"
    end

    if blocked_ip?(host)
      raise UnsafeUrlError, "URL resolves to a blocked address"
    end

    resolve_and_check!(host)
    true
  end

  private

  def parse_uri!(url)
    uri = URI.parse(url)
    unless %w[http https].include?(uri.scheme&.downcase)
      raise UnsafeUrlError, "Only http and https URLs are allowed"
    end
    uri
  rescue URI::InvalidURIError
    raise UnsafeUrlError, "URL is invalid"
  end

  def blocked_ip?(host)
    ip = IPAddr.new(host)
    private_or_metadata?(ip)
  rescue IPAddr::InvalidAddressError
    false
  end

  def resolve_and_check!(host)
    addresses = Resolv.getaddresses(host)
    raise UnsafeUrlError, "URL host could not be resolved" if addresses.empty?

    addresses.each do |address|
      ip = IPAddr.new(address)
      raise UnsafeUrlError, "URL resolves to a blocked address" if private_or_metadata?(ip)
    end
  end

  def private_or_metadata?(ip)
    normalized = ip.ipv6? && ip.ipv4_mapped ? ip.ipv4_mapped : ip
    return true if normalized.loopback?
    return true if normalized.private?
    return true if normalized.link_local?

    metadata = IPAddr.new("169.254.0.0/16")
    metadata.include?(normalized)
  rescue IPAddr::InvalidAddressError
    true
  end
end
