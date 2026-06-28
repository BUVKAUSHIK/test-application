require "test_helper"

class UrlSafetyServiceTest < ActiveSupport::TestCase
  test "allows public https urls" do
    assert UrlSafetyService.call!("https://example.com")
  end

  test "blocks localhost" do
    assert_raises(UrlSafetyService::UnsafeUrlError) do
      UrlSafetyService.call!("https://localhost/test")
    end
  end

  test "blocks private ip literals" do
    assert_raises(UrlSafetyService::UnsafeUrlError) do
      UrlSafetyService.call!("https://127.0.0.1/test")
    end
  end

  test "blocks non-http schemes" do
    assert_raises(UrlSafetyService::UnsafeUrlError) do
      UrlSafetyService.call!("javascript:alert(1)")
    end
  end
end
