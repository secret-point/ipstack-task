require "rails_helper"

RSpec.describe Geolocator::Resolver do
  let(:provider) { instance_double(Geolocator::Providers::Base) }

  subject(:resolver) { described_class.new(provider: provider) }

  describe "#call" do
    it "merges provider data with the classified query for an IP" do
      allow(provider).to receive(:lookup).with("8.8.8.8").and_return(
        ip: "8.8.8.8", country_code: "US", hostname: nil, raw_response: { "ip" => "8.8.8.8" }
      )

      result = resolver.call("8.8.8.8")

      expect(result).to include(query: "8.8.8.8", ip: "8.8.8.8", url: nil, country_code: "US")
    end

    it "preserves the original url and resolved ip for a URL query" do
      allow(Resolv).to receive(:getaddress).with("github.com").and_return("140.82.121.3")
      allow(provider).to receive(:lookup).with("140.82.121.3").and_return(
        ip: "140.82.121.3", hostname: nil, country_code: "US", raw_response: {}
      )

      result = resolver.call("https://github.com")

      expect(result).to include(
        query: "https://github.com",
        url: "https://github.com",
        ip: "140.82.121.3",
        hostname: "github.com"
      )
    end

    it "falls back to the classified ip when the provider omits it" do
      allow(provider).to receive(:lookup).and_return(ip: nil, hostname: nil, raw_response: {})

      expect(resolver.call("8.8.8.8")[:ip]).to eq("8.8.8.8")
    end

    it "propagates InvalidQuery for blank input without calling the provider" do
      expect(provider).not_to receive(:lookup)
      expect { resolver.call("") }.to raise_error(Geolocator::InvalidQuery)
    end
  end

  describe "provider selection" do
    it "defaults to the ipstack provider" do
      expect(Geolocator.provider_class).to eq(Geolocator::Providers::Ipstack)
    end

    it "raises ConfigurationError for an unknown provider" do
      allow(ENV).to receive(:fetch).and_call_original
      allow(ENV).to receive(:fetch).with("GEOLOCATION_PROVIDER", "ipstack").and_return("nope")

      expect { Geolocator.provider_class }.to raise_error(Geolocator::ConfigurationError)
    end
  end
end
