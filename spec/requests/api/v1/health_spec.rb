require "rails_helper"

RSpec.describe "API V1 Health", type: :request do
  it "returns database and redis status" do
    get api_v1_health_path

    expect(response).to have_http_status(:ok)
    json = response.parsed_body
    expect(json["status"]).to eq("ok")
    expect(json["database"]).to eq("ok")
    expect(json["redis"]).to eq("ok")
  end
end
