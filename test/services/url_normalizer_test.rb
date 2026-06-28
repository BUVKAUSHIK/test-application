require "test_helper"

class UrlNormalizerTest < ActiveSupport::TestCase
  test "prepends https to bare domain" do
    assert_equal "https://acme.com", UrlNormalizer.call("acme.com")
  end

  test "strips www from host" do
    assert_equal "https://acme.com/pricing", UrlNormalizer.call("https://www.acme.com/pricing")
  end

  test "upgrades http to https" do
    assert_equal "https://acme.com", UrlNormalizer.call("http://acme.com")
  end

  test "strips trailing slash from path" do
    assert_equal "https://acme.com/pricing", UrlNormalizer.call("https://acme.com/pricing/")
  end

  test "returns nil for invalid url" do
    assert_nil UrlNormalizer.call("not a url")
  end
end
