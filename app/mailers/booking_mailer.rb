class BookingMailer < ApplicationMailer
  def confirmation(booking)
    @booking = booking
    @space = booking.space
    @customer = booking.customer

    mail(
      to: @customer.email,
      subject: "Booking Confirmed: #{@space.name} (##{@booking.id})"
    )
  end
end
