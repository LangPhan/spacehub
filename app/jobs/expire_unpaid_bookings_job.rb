class ExpireUnpaidBookingsJob < ApplicationJob
  queue_as :default

  def perform
    expired_count = 0
    Booking.stale_unpaid.find_each do |booking|
      booking.update!(status: :cancelled, payment_status: :failed)
      expired_count += 1
    end
    Rails.logger.info("[ExpireUnpaidBookingsJob] Expired #{expired_count} stale unpaid bookings.")
    expired_count
  end
end
