require "rails_helper"

RSpec.describe "API V1 Spaces", type: :request do
  let!(:sg_space) { create(:space, name: "Raffles FinTech Hub", city: "Singapore", hourly_rate: 90, capacity: 15) }
  let!(:hn_space) { create(:space, :hanoi, name: "Ba Dinh Suite", hourly_rate: 60) }

  it "returns paginated spaces filtered by geo coordinates and city" do
    get api_v1_spaces_path, params: { lat: 1.2834, lng: 103.8607, radius: 5 }

    expect(response).to have_http_status(:ok)
    json = response.parsed_body
    expect(json["data"].pluck("slug")).to contain_exactly(sg_space.slug)
    expect(json["data"].pluck("slug")).not_to include(hn_space.slug)
    expect(json["data"].first["distance_km"]).to be_a(Numeric)
    expect(json["meta"]["count"]).to eq(1)
  end

  it "returns real-time price preview and availability" do
    start_t = 2.days.from_now.change(hour: 9, min: 0).strftime("%Y-%m-%d %H:%M")
    end_t = 2.days.from_now.change(hour: 11, min: 0).strftime("%Y-%m-%d %H:%M")

    post price_preview_api_v1_space_path(sg_space), params: {
      start_time: start_t,
      end_time: end_t,
      guests_count: 4
    }

    expect(response).to have_http_status(:ok)
    json = response.parsed_body
    expect(json["available"]).to be(true)
    expect(json["hours"]).to eq(2.0)
    expect(json["subtotal"]).to eq(180.0)
  end
end
