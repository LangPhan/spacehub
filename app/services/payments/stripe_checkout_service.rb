module Payments
  class StripeCheckoutService
    Result = Struct.new(:url, :mode, :session_id, keyword_init: true)

    def initialize(booking:, success_url:, cancel_url:, demo_checkout_url:)
      @booking = booking
      @success_url = success_url
      @cancel_url = cancel_url
      @demo_checkout_url = demo_checkout_url
    end

    def call
      if StripeConfig.configured?
        create_real_stripe_session
      else
        create_demo_session
      end
    end

    private

    def create_real_stripe_session
      session = Stripe::Checkout::Session.create(
        mode: "payment",
        customer_email: @booking.customer.email,
        line_items: [
          {
            quantity: 1,
            price_data: {
              currency: @booking.space.currency.downcase,
              unit_amount: (@booking.total_amount * 100).to_i,
              product_data: {
                name: "SpaceHub Booking: #{@booking.space.name}",
                description: "#{@booking.duration_hours} hrs on #{@booking.start_time.strftime('%d %b %Y %H:%M')}"
              }
            }
          }
        ],
        metadata: {
          booking_id: @booking.id.to_s,
          space_slug: @booking.space.slug
        },
        success_url: @success_url,
        cancel_url: @cancel_url
      )

      @booking.update!(stripe_session_id: session.id)
      Result.new(url: session.url, mode: :stripe, session_id: session.id)
    end

    def create_demo_session
      session_id = "demo_cs_#{SecureRandom.hex(12)}"
      @booking.update!(stripe_session_id: session_id)
      Result.new(url: @demo_checkout_url, mode: :demo, session_id: session_id)
    end
  end
end
