class BookingConfirmationJob < ApplicationJob
  queue_as :mailers

  def perform(booking_id)
    booking = Booking.includes(:space, :customer).find_by(id: booking_id)
    return if booking.blank? || booking.cancelled?

    BookingMailer.confirmation(booking).deliver_now
  end
end
