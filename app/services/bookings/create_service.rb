module Bookings
  class CreateService
    Result = Struct.new(:success, :booking, :errors, keyword_init: true) do
      def success?
        success
      end
    end

    def initialize(space:, customer:, params:)
      @space = space
      @customer = customer
      @params = params
    end

    def call
      unless @space.published?
        return Result.new(success: false, booking: nil, errors: ["This space is not currently accepting bookings."])
      end

      @space.with_lock do
        pricing = calculate_pricing
        return Result.new(success: false, booking: nil, errors: pricing.errors) unless pricing.available?

        booking = build_booking(pricing)
        return Result.new(success: true, booking: booking, errors: []) if booking.save

        Result.new(success: false, booking: booking, errors: booking.errors.full_messages)
      end
    end

    private

    def calculate_pricing
      PricingCalculator.new(
        space: @space,
        start_time: @params[:start_time],
        end_time: @params[:end_time],
        guests_count: @params[:guests_count] || 1
      ).calculate
    end

    def build_booking(pricing)
      @space.bookings.new(
        customer: @customer,
        start_time: @params[:start_time],
        end_time: @params[:end_time],
        guests_count: @params[:guests_count] || 1,
        notes: @params[:notes],
        subtotal: pricing.subtotal,
        service_fee: pricing.service_fee,
        tax_amount: pricing.tax_amount,
        total_amount: pricing.total_amount,
        status: :pending,
        payment_status: :unpaid
      )
    end
  end
end
