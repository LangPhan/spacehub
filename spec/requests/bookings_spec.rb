require "rails_helper"

RSpec.describe "Bookings workflow", type: :request do
  let(:customer) { create(:user) }
  let(:space) { create(:space, hourly_rate: 100) }

  before { sign_in customer }

  it "creates a booking, redirects to demo checkout, and confirms payment" do
    start_t = 2.days.from_now.change(hour: 10, min: 0).strftime("%Y-%m-%d %H:%M")
    end_t = 2.days.from_now.change(hour: 12, min: 0).strftime("%Y-%m-%d %H:%M")

    expect do
      post bookings_path, params: {
        booking: {
          space_slug: space.slug,
          start_time: start_t,
          end_time: end_t,
          guests_count: 4
        }
      }
    end.to change(Booking, :count).by(1)

    booking = Booking.last
    expect(response).to redirect_to(checkout_booking_path(booking))

    post simulate_payment_booking_path(booking)
    expect(response).to redirect_to(payment_success_booking_path(booking))
    expect(booking.reload).to be_confirmed
    expect(booking).to be_paid
  end
end
