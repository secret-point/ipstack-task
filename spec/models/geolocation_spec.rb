require "rails_helper"

RSpec.describe Geolocation, type: :model do
  subject { build(:geolocation) }

  it { is_expected.to validate_presence_of(:query) }
  it { is_expected.to validate_presence_of(:ip) }
  it { is_expected.to validate_uniqueness_of(:query).case_insensitive }

  describe ".locate" do
    let!(:by_ip) { create(:geolocation, query: "8.8.8.8", ip: "8.8.8.8") }
    let!(:by_url) { create(:geolocation, :url, query: "https://github.com", ip: "140.82.121.3", url: "https://github.com") }

    it "finds a record by its query" do
      expect(described_class.locate("8.8.8.8")).to contain_exactly(by_ip)
    end

    it "finds a url-keyed record by its resolved ip" do
      expect(described_class.locate("140.82.121.3")).to contain_exactly(by_url)
    end

    it "finds a record by its url" do
      expect(described_class.locate("https://github.com")).to contain_exactly(by_url)
    end

    it "returns an empty relation for a blank value" do
      expect(described_class.locate("  ")).to be_empty
    end
  end

  describe ".locate!" do
    it "raises RecordNotFound when nothing matches" do
      expect { described_class.locate!("203.0.113.1") }.to raise_error(ActiveRecord::RecordNotFound)
    end
  end
end
