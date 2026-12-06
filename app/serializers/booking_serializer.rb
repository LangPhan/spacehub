class BookingSerializer
  def initialize(booking)
    @booking = booking
  end

  def as_json(*)
    {
      id: @booking.id,
      space_id: @booking.space_id,
      space_name: @booking.space.name,
      space_slug: @booking.space.slug,
      customer_id: @booking.customer_id,
      start_time: @booking.start_time.iso8601,
      end_time: @booking.end_time.iso8601,
      duration_hours: @booking.duration_hours,
      guests_count: @booking.guests_count,
      subtotal: @booking.subtotal.to_f,
      service_fee: @booking.service_fee.to_f,
      tax_amount: @booking.tax_amount.to_f,
      total_amount: @booking.total_amount.to_f,
      currency: @booking.space.currency,
      status: @booking.status,
      payment_status: @booking.payment_status,
      confirmed_at: @booking.confirmed_at&.iso8601,
      created_at: @booking.created_at.iso8601
    }
  end
end
