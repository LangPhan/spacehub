class BookingsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_booking, only: %i[show cancel checkout simulate_payment payment_success]

  def index
    set_meta_tags(title: "My Bookings")
    scope = current_user.bookings.includes(space: :host).recent_first
    @pagy, @bookings = pagy(scope, limit: 10)
  end

  def show
    authorize! :read, @booking
    set_meta_tags(title: "Booking ##{@booking.id}")
  end

  def create
    @space = Space.find_by!(slug: booking_params[:space_slug])
    authorize! :create, Booking

    result = Bookings::CreateService.new(
      space: @space,
      customer: current_user,
      params: booking_params
    ).call

    unless result.success?
      redirect_to space_path(@space), alert: result.errors.to_sentence
      return
    end

    booking = result.booking
    checkout = Payments::StripeCheckoutService.new(
      booking: booking,
      success_url: payment_success_booking_url(booking),
      cancel_url: booking_url(booking),
      demo_checkout_url: checkout_booking_path(booking)
    ).call

    redirect_to checkout.url, allow_other_host: true, status: :see_other
  end

  def checkout
    authorize! :checkout, @booking
    set_meta_tags(title: "Complete Payment — Booking ##{@booking.id}")

    return unless @booking.paid?

    redirect_to booking_path(@booking), notice: "This booking has already been paid."
  end

  def simulate_payment
    authorize! :simulate_payment, @booking

    if StripeConfig.configured?
      redirect_to booking_path(@booking), alert: "Simulated payment is disabled when live Stripe keys are configured."
      return
    end

    Payments::ConfirmPaymentService.new(booking: @booking).call
    redirect_to payment_success_booking_path(@booking), notice: "Payment confirmed! A confirmation email has been queued via Sidekiq."
  end

  def payment_success
    authorize! :payment_success, @booking
    set_meta_tags(title: "Booking Confirmed ##{@booking.id}")
  end

  def cancel
    authorize! :cancel, @booking

    if @booking.cancellable?
      @booking.cancel!
      HostAnalyticsQuery.bust_cache_for!(@booking)
      redirect_to bookings_path, notice: "Booking ##{@booking.id} has been cancelled."
    else
      redirect_to booking_path(@booking), alert: "This booking cannot be cancelled."
    end
  end

  private

  def set_booking
    @booking = Booking.includes(:space, :customer).find(params[:id])
  end

  def booking_params
    params.require(:booking).permit(:space_slug, :start_time, :end_time, :guests_count, :notes)
  end
end
