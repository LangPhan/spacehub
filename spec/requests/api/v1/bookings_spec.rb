require "rails_helper"

RSpec.describe "API V1 Bookings", type: :request do
  let(:customer) { create(:user) }
  let(:space) { create(:space, hourly_rate: 75) }
  let(:headers) { { "Authorization" => "Bearer #{customer.api_token}" } }

  it "rejects unauthenticated requests" do
    get api_v1_bookings_path
    expect(response).to have_http_status(:unauthorized)
  end

  it "allows creating and cancelling bookings via Bearer api_token" do
    start_t = 3.days.from_now.change(hour: 10, min: 0).iso8601
    end_t = 3.days.from_now.change(hour: 12, min: 0).iso8601

    post api_v1_bookings_path, headers: headers, params: {
      booking: {
        space_slug: space.slug,
        start_time: start_t,
        end_time: end_t,
        guests_count: 3
      }
    }

    expect(response).to have_http_status(:created)
    booking_id = response.parsed_body.dig("data", "id")

    patch cancel_api_v1_booking_path(booking_id), headers: headers
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.dig("data", "status")).to eq("cancelled")
  end
end
