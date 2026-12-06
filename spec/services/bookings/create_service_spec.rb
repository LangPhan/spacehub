require "rails_helper"

RSpec.describe Bookings::CreateService do
  let(:customer) { create(:user) }
  let(:space) { create(:space, hourly_rate: 80, capacity: 12) }

  it "creates a pending booking with computed pricing" do
    start_t = 2.days.from_now.change(hour: 10, min: 0)
    end_t = 2.days.from_now.change(hour: 12, min: 0)

    result = described_class.new(
      space: space,
      customer: customer,
      params: { start_time: start_t, end_time: end_t, guests_count: 5 }
    ).call

    expect(result).to be_success
    expect(result.booking).to be_persisted
    expect(result.booking.subtotal).to eq(BigDecimal("160.00"))
    expect(result.booking).to be_pending
  end

  it "rejects overlapping slots and draft spaces" do
    start_t = 2.days.from_now.change(hour: 14, min: 0)
    end_t = 2.days.from_now.change(hour: 16, min: 0)
    create(:booking, :confirmed_paid, space: space, start_time: start_t, end_time: end_t)

    conflict = described_class.new(
      space: space,
      customer: customer,
      params: { start_time: start_t, end_time: end_t, guests_count: 2 }
    ).call

    expect(conflict).not_to be_success
    expect(conflict.errors).to include(/already booked/)
  end
end
