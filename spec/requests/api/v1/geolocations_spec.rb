require "rails_helper"

RSpec.describe "Api::V1::Geolocations", type: :request do
  describe "authentication" do
    it "rejects requests without a valid API key" do
      get "/api/v1/geolocations", headers: json_headers

      expect(response).to have_http_status(:unauthorized)
      expect(json_body["errors"].first["title"]).to eq("Unauthorized")
    end

    it "accepts a valid bearer token" do
      get "/api/v1/geolocations", headers: auth_headers

      expect(response).to have_http_status(:ok)
    end

    it "accepts the X-Api-Key header" do
      get "/api/v1/geolocations", headers: json_headers.merge("X-Api-Key" => "test-api-key")

      expect(response).to have_http_status(:ok)
    end
  end

  describe "GET /api/v1/geolocations" do
    it "returns all stored geolocations as a JSON:API collection" do
      create(:geolocation, query: "8.8.8.8", ip: "8.8.8.8")

      get "/api/v1/geolocations", headers: auth_headers

      expect(response).to have_http_status(:ok)
      expect(json_body["data"]).to be_an(Array)
      expect(json_body["data"].first["type"]).to eq("geolocations")
      expect(json_body["data"].first["attributes"]["ip"]).to eq("8.8.8.8")
    end

    it "filters by country code" do
      create(:geolocation, query: "8.8.8.8", ip: "8.8.8.8", country_code: "US")
      create(:geolocation, query: "1.1.1.1", ip: "1.1.1.1", country_code: "AU")

      get "/api/v1/geolocations", params: { filter: { country_code: "AU" } }, headers: auth_headers

      expect(json_body["data"].size).to eq(1)
      expect(json_body["data"].first["attributes"]["ip"]).to eq("1.1.1.1")
    end
  end

  describe "POST /api/v1/geolocations" do
    let(:payload) { { data: { type: "geolocations", attributes: { query: "8.8.8.8" } } } }

    it "resolves and stores a geolocation for an IP" do
      stub_ipstack_success("8.8.8.8")

      expect do
        post "/api/v1/geolocations", params: payload.to_json, headers: auth_headers
      end.to change(Geolocation, :count).by(1)

      expect(response).to have_http_status(:created)
      expect(json_body["data"]["attributes"]["country_code"]).to eq("US")
      expect(json_body["data"]["attributes"]["latitude"]).to eq(40.5369)
    end

    it "accepts a top-level query attribute" do
      stub_ipstack_success("8.8.8.8")

      post "/api/v1/geolocations", params: { query: "8.8.8.8" }.to_json, headers: auth_headers

      expect(response).to have_http_status(:created)
    end

    it "resolves and stores a geolocation for a URL" do
      allow(Resolv).to receive(:getaddress).with("github.com").and_return("140.82.121.3")
      stub_ipstack_success("140.82.121.3")

      post "/api/v1/geolocations",
           params: { data: { attributes: { query: "https://github.com" } } }.to_json,
           headers: auth_headers

      expect(response).to have_http_status(:created)
      expect(json_body["data"]["attributes"]["url"]).to eq("https://github.com")
      expect(json_body["data"]["attributes"]["hostname"]).to eq("github.com")
    end

    it "updates the existing record instead of duplicating it" do
      stub_ipstack_success("8.8.8.8")
      post "/api/v1/geolocations", params: payload.to_json, headers: auth_headers

      expect do
        post "/api/v1/geolocations", params: payload.to_json, headers: auth_headers
      end.not_to change(Geolocation, :count)

      expect(response).to have_http_status(:ok)
    end

    it "returns 422 for a blank query" do
      post "/api/v1/geolocations",
           params: { data: { attributes: { query: "" } } }.to_json,
           headers: auth_headers

      expect(response).to have_http_status(:unprocessable_entity)
      expect(json_body["errors"].first["title"]).to eq("Invalid query")
    end

    it "returns 422 for an unresolvable host" do
      allow(Resolv).to receive(:getaddress).and_raise(Resolv::ResolvError)

      post "/api/v1/geolocations",
           params: { data: { attributes: { query: "nope.invalid" } } }.to_json,
           headers: auth_headers

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "returns 502 when the provider reports an error" do
      stub_ipstack_error("8.8.8.8")

      post "/api/v1/geolocations", params: payload.to_json, headers: auth_headers

      expect(response).to have_http_status(:bad_gateway)
      expect(json_body["errors"].first["title"]).to eq("Geolocation provider error")
    end
  end

  describe "GET /api/v1/geolocations/:id" do
    it "returns a stored geolocation by IP" do
      create(:geolocation, query: "8.8.8.8", ip: "8.8.8.8")

      get "/api/v1/geolocations/8.8.8.8", headers: auth_headers

      expect(response).to have_http_status(:ok)
      expect(json_body["data"]["attributes"]["ip"]).to eq("8.8.8.8")
    end

    it "returns a url-keyed record looked up by its resolved ip" do
      create(:geolocation, :url, query: "https://github.com", ip: "140.82.121.3", url: "https://github.com")

      get "/api/v1/geolocations/140.82.121.3", headers: auth_headers

      expect(response).to have_http_status(:ok)
      expect(json_body["data"]["attributes"]["url"]).to eq("https://github.com")
    end

    it "returns 404 when the record does not exist" do
      get "/api/v1/geolocations/203.0.113.7", headers: auth_headers

      expect(response).to have_http_status(:not_found)
      expect(json_body["errors"].first["title"]).to eq("Not found")
    end
  end

  describe "DELETE /api/v1/geolocations/:id" do
    it "deletes a stored geolocation" do
      create(:geolocation, query: "8.8.8.8", ip: "8.8.8.8")

      expect do
        delete "/api/v1/geolocations/8.8.8.8", headers: auth_headers
      end.to change(Geolocation, :count).by(-1)

      expect(response).to have_http_status(:no_content)
    end

    it "returns 404 when deleting a missing record" do
      delete "/api/v1/geolocations/203.0.113.7", headers: auth_headers

      expect(response).to have_http_status(:not_found)
    end
  end
end
