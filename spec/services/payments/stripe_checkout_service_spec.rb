require "rails_helper"

RSpec.describe Payments::StripeCheckoutService do
  let(:booking) { create(:booking, stripe_session_id: nil) }

  it "uses local demo checkout when Stripe is not configured" do
    allow(StripeConfig).to receive(:configured?).and_return(false)

    result = described_class.new(
      booking: booking,
      success_url: "http://example.com/success",
      cancel_url: "http://example.com/cancel",
      demo_checkout_url: "/bookings/#{booking.id}/checkout"
    ).call

    expect(result.mode).to eq(:demo)
    expect(result.url).to eq("/bookings/#{booking.id}/checkout")
    expect(booking.reload.stripe_session_id).to start_with("demo_cs_")
  end

  it "creates a Stripe Checkout Session when Stripe is configured" do
    allow(StripeConfig).to receive(:configured?).and_return(true)
    fake_session = Stripe::Checkout::Session.construct_from(
      id: "cs_live_123",
      url: "https://checkout.stripe.com/pay/cs_live_123"
    )
    allow(Stripe::Checkout::Session).to receive(:create).and_return(fake_session)

    result = described_class.new(
      booking: booking,
      success_url: "http://example.com/success",
      cancel_url: "http://example.com/cancel",
      demo_checkout_url: "/bookings/#{booking.id}/checkout"
    ).call

    expect(result.mode).to eq(:stripe)
    expect(result.url).to eq("https://checkout.stripe.com/pay/cs_live_123")
    expect(booking.reload.stripe_session_id).to eq("cs_live_123")
  end
end
