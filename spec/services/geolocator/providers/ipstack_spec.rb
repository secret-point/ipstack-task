require "rails_helper"

RSpec.describe Geolocator::Providers::Ipstack do
  subject(:provider) { described_class.new(access_key: "test-access-key") }

  describe "#lookup" do
    it "returns normalized attributes on success" do
      stub_ipstack_success("8.8.8.8")

      result = provider.lookup("8.8.8.8")

      expect(result).to include(
        ip: "8.8.8.8",
        country_code: "US",
        country_name: "United States",
        city: "Glenmont",
        latitude: 40.5369,
        longitude: -82.1287
      )
      expect(result[:raw_response]).to be_a(Hash)
    end

    it "raises ConfigurationError when the access key is missing" do
      provider = described_class.new(access_key: "")

      expect { provider.lookup("8.8.8.8") }.to raise_error(Geolocator::ConfigurationError)
    end

    it "raises ProviderError on an ipstack error payload" do
      stub_ipstack_error("8.8.8.8", info: "invalid access key")

      expect { provider.lookup("8.8.8.8") }.to raise_error(Geolocator::ProviderError, /invalid access key/)
    end

    it "raises ProviderError on an HTTP error status" do
      stub_request(:get, %r{http://api\.ipstack\.com/.*}).to_return(status: 500, body: "boom")

      expect { provider.lookup("8.8.8.8") }.to raise_error(Geolocator::ProviderError, /HTTP 500/)
    end

    it "raises ProviderError on a non-JSON response" do
      stub_request(:get, %r{http://api\.ipstack\.com/.*})
        .to_return(status: 200, body: "<html>nope</html>")

      expect { provider.lookup("8.8.8.8") }.to raise_error(Geolocator::ProviderError, /non-JSON/)
    end

    it "raises ProviderError on a connection timeout" do
      stub_request(:get, %r{http://api\.ipstack\.com/.*}).to_timeout

      expect { provider.lookup("8.8.8.8") }.to raise_error(Geolocator::ProviderError, /request failed/)
    end
  end
end
