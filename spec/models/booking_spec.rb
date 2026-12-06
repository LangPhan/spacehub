require "rails_helper"

RSpec.describe Booking, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:space).counter_cache(true) }
    it { is_expected.to belong_to(:customer).class_name("User") }
  end

  describe "pricing and validations" do
    let(:space) { create(:space, hourly_rate: 100.0, capacity: 10) }

    it "computes subtotal, 10% service fee, and 9% GST automatically" do
      booking = create(
        :booking,
        space: space,
        start_time: 2.days.from_now.change(hour: 9, min: 0),
        end_time: 2.days.from_now.change(hour: 11, min: 0)
      )

      expect(booking.subtotal).to eq(BigDecimal("200.00"))
      expect(booking.service_fee).to eq(BigDecimal("20.00"))
      expect(booking.tax_amount).to eq(BigDecimal("19.80"))
      expect(booking.total_amount).to eq(BigDecimal("239.80"))
    end

    it "prevents overlapping active bookings for the same space" do
      start_t = 3.days.from_now.change(hour: 10, min: 0)
      end_t = 3.days.from_now.change(hour: 13, min: 0)
      create(:booking, :confirmed_paid, space: space, start_time: start_t, end_time: end_t)

      overlapping = build(
        :booking,
        space: space,
        start_time: start_t + 1.hour,
        end_time: end_t + 1.hour
      )

      expect(overlapping).not_to be_valid
      expect(overlapping.errors[:base]).to include(/overlaps with an existing booking/)
    end

    it "allows booking in a slot whose previous booking was cancelled" do
      start_t = 4.days.from_now.change(hour: 10, min: 0)
      end_t = 4.days.from_now.change(hour: 12, min: 0)
      create(:booking, space: space, start_time: start_t, end_time: end_t, status: :cancelled)

      fresh = build(:booking, space: space, start_time: start_t, end_time: end_t)
      expect(fresh).to be_valid
    end
  end
end
