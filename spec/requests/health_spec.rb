require "rails_helper"

RSpec.describe "Health", type: :request do
  it "responds with ok without authentication" do
    get "/health"

    expect(response).to have_http_status(:ok)
    expect(json_body["status"]).to eq("ok")
  end
end
