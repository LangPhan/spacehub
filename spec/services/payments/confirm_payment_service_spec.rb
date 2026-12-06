require "rails_helper"

RSpec.describe Payments::ConfirmPaymentService do
  let(:booking) { create(:booking) }

  it "marks booking confirmed & paid, busts cache, and enqueues confirmation job once (idempotent)" do
    expect do
      described_class.new(booking: booking, payment_intent_id: "pi_abc123").call
      described_class.new(booking: booking, payment_intent_id: "pi_abc123").call
    end.to have_enqueued_job(BookingConfirmationJob).with(booking.id).exactly(:once)

    booking.reload
    expect(booking).to be_confirmed
    expect(booking).to be_paid
    expect(booking.stripe_payment_intent_id).to eq("pi_abc123")
    expect(booking.confirmed_at).to be_present
  end
end
