require "rails_helper"

RSpec.describe BookingConfirmationJob, type: :job do
  it "sends confirmation email for active confirmed booking" do
    booking = create(:booking, :confirmed_paid)

    expect do
      described_class.perform_now(booking.id)
    end.to change { ActionMailer::Base.deliveries.count }.by(1)

    mail = ActionMailer::Base.deliveries.last
    expect(mail.to).to contain_exactly(booking.customer.email)
    expect(mail.subject).to include(booking.space.name)
  end
end
