module Webhooks
  class StripeController < ApplicationController
    skip_forgery_protection

    def create
      payload = request.body.read
      sig_header = request.env["HTTP_STRIPE_SIGNATURE"]

      event = Stripe::Webhook.construct_event(
        payload,
        sig_header,
        StripeConfig.webhook_secret.to_s
      )

      handle_event(event)
      render json: { received: true }, status: :ok
    rescue JSON::ParserError, Stripe::SignatureVerificationError => e
      Rails.logger.warn("[StripeWebhook] Verification failed: #{e.message}")
      render json: { error: "Invalid webhook signature" }, status: :bad_request
    end

    private

    def handle_event(event)
      case event.type
      when "checkout.session.completed"
        handle_checkout_completed(event.data.object)
      when "payment_intent.payment_failed"
        handle_payment_failed(event.data.object)
      end
    end

    def handle_checkout_completed(session)
      booking = find_booking_from_session(session)
      return if booking.blank?

      intent_id = session.respond_to?(:payment_intent) ? session.payment_intent : session["payment_intent"]
      Payments::ConfirmPaymentService.new(booking: booking, payment_intent_id: intent_id).call
    end

    def handle_payment_failed(intent)
      intent_id = intent.respond_to?(:id) ? intent.id : intent["id"]
      booking = Booking.find_by(stripe_payment_intent_id: intent_id)
      booking&.update!(payment_status: :failed) if booking&.unpaid?
    end

    def find_booking_from_session(session)
      session_id = session.respond_to?(:id) ? session.id : session["id"]
      metadata = session.respond_to?(:metadata) ? session.metadata : session["metadata"]
      booking_id = metadata.respond_to?(:booking_id) ? metadata.booking_id : metadata&.[]("booking_id")

      Booking.find_by(stripe_session_id: session_id) || Booking.find_by(id: booking_id)
    end
  end
end
