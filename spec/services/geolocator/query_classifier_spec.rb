require "rails_helper"

RSpec.describe Geolocator::QueryClassifier do
  describe ".call" do
    it "classifies a bare IPv4 address" do
      expect(described_class.call("8.8.8.8")).to eq(query: "8.8.8.8", ip: "8.8.8.8", url: nil, hostname: nil)
    end

    it "classifies an IPv6 address" do
      result = described_class.call("2001:4860:4860::8888")
      expect(result[:ip]).to eq("2001:4860:4860::8888")
      expect(result[:url]).to be_nil
    end

    it "resolves a full URL to an IP and keeps the original url" do
      allow(Resolv).to receive(:getaddress).with("github.com").and_return("140.82.121.3")

      result = described_class.call("https://github.com/explore")

      expect(result).to eq(
        query: "https://github.com/explore",
        ip: "140.82.121.3",
        url: "https://github.com/explore",
        hostname: "github.com"
      )
    end

    it "resolves a bare hostname" do
      allow(Resolv).to receive(:getaddress).with("example.com").and_return("93.184.216.34")

      result = described_class.call("example.com")

      expect(result[:ip]).to eq("93.184.216.34")
      expect(result[:hostname]).to eq("example.com")
    end

    it "strips surrounding whitespace" do
      expect(described_class.call("  8.8.8.8  ")[:query]).to eq("8.8.8.8")
    end

    it "raises InvalidQuery for a blank value" do
      expect { described_class.call("   ") }.to raise_error(Geolocator::InvalidQuery)
    end

    it "raises UnresolvableHost when DNS resolution fails" do
      allow(Resolv).to receive(:getaddress).and_raise(Resolv::ResolvError)

      expect { described_class.call("does-not-exist.invalid") }.to raise_error(Geolocator::UnresolvableHost)
    end
  end
end
