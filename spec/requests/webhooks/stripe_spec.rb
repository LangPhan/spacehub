require "rails_helper"

RSpec.describe "Stripe Webhooks", type: :request do
  let(:booking) { create(:booking, stripe_session_id: "cs_test_webhook_1") }
  let(:secret) { "whsec_test_secret_123" }

  let(:payload) do
    {
      id: "evt_test_1",
      type: "checkout.session.completed",
      data: {
        object: {
          id: booking.stripe_session_id,
          payment_intent: "pi_webhook_999",
          metadata: { booking_id: booking.id.to_s }
        }
      }
    }.to_json
  end

  before do
    allow(StripeConfig).to receive(:webhook_secret).and_return(secret)
  end

  it "confirms booking payment on valid checkout.session.completed webhook" do
    timestamp = Time.current
    signature = Stripe::Webhook::Signature.compute_signature(timestamp, payload, secret)
    header = Stripe::Webhook::Signature.generate_header(timestamp, signature)

    post webhooks_stripe_path, params: payload, headers: {
      "CONTENT_TYPE" => "application/json",
      "HTTP_STRIPE_SIGNATURE" => header
    }

    expect(response).to have_http_status(:ok)
    expect(booking.reload).to be_confirmed
    expect(booking).to be_paid
    expect(booking.stripe_payment_intent_id).to eq("pi_webhook_999")
  end

  it "returns 400 Bad Request for invalid webhook signature" do
    post webhooks_stripe_path, params: "{}", headers: {
      "CONTENT_TYPE" => "application/json",
      "HTTP_STRIPE_SIGNATURE" => "t=123,v1=invalid"
    }

    expect(response).to have_http_status(:bad_request)
  end
end
