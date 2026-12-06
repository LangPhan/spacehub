require "rails_helper"

RSpec.describe ExpireUnpaidBookingsJob, type: :job do
  it "expires stale unpaid pending bookings older than 30 minutes" do
    stale = create(:booking, status: :pending, payment_status: :unpaid)
    stale.update_column(:created_at, 45.minutes.ago)
    fresh = create(:booking, status: :pending, payment_status: :unpaid)

    described_class.perform_now

    expect(stale.reload).to be_cancelled
    expect(stale).to be_failed
    expect(fresh.reload).to be_pending
  end
end
