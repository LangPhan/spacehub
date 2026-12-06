module Payments
  class ConfirmPaymentService
    def initialize(booking:, payment_intent_id: nil)
      @booking = booking
      @payment_intent_id = payment_intent_id
    end

    def call
      newly_confirmed = false

      @booking.with_lock do
        return @booking if @booking.paid? && @booking.confirmed?

        @booking.update!(
          status: :confirmed,
          payment_status: :paid,
          confirmed_at: Time.current,
          stripe_payment_intent_id: @payment_intent_id.presence ||
                                    @booking.stripe_payment_intent_id ||
                                    "pi_demo_#{SecureRandom.hex(8)}"
        )
        newly_confirmed = true
      end

      if newly_confirmed
        HostAnalyticsQuery.bust_cache_for!(@booking)
        BookingConfirmationJob.perform_later(@booking.id)
      end

      @booking
    end
  end
end
