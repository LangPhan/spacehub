require "rails_helper"

RSpec.describe Ability, type: :model do
  let(:host) { create(:user, :host) }
  let(:other_host) { create(:user, :host) }
  let(:customer) { create(:user) }
  let(:admin) { create(:user, :admin) }

  let(:published_space) { create(:space, host: host, status: :published) }
  let(:draft_space) { create(:space, :draft, host: host) }
  let(:other_space) { create(:space, host: other_host, status: :published) }

  describe "guest permissions" do
    subject(:ability) { described_class.new(nil) }

    it "allows reading published spaces only" do
      expect(ability).to be_able_to(:read, published_space)
      expect(ability).not_to be_able_to(:read, draft_space)
      expect(Space.accessible_by(ability)).to include(published_space)
      expect(Space.accessible_by(ability)).not_to include(draft_space)
    end
  end

  describe "customer permissions" do
    subject(:ability) { described_class.new(customer) }

    it "manages own bookings and cannot manage spaces or host dashboard" do
      own_booking = create(:booking, customer: customer, space: published_space)
      other_booking = create(
        :booking,
        space: published_space,
        start_time: 4.days.from_now.change(hour: 10, min: 0),
        end_time: 4.days.from_now.change(hour: 12, min: 0)
      )

      expect(ability).to be_able_to(:read, own_booking)
      expect(ability).to be_able_to(:cancel, own_booking)
      expect(ability).not_to be_able_to(:read, other_booking)
      expect(ability).not_to be_able_to(:read, :host_dashboard)
      expect(ability).not_to be_able_to(:manage, published_space)
    end
  end

  describe "host permissions" do
    subject(:ability) { described_class.new(host) }

    it "manages own spaces and host dashboard, not other hosts' spaces" do
      expect(ability).to be_able_to(:read, :host_dashboard)
      expect(ability).to be_able_to(:manage, published_space)
      expect(ability).not_to be_able_to(:manage, other_space)
    end
  end

  describe "admin permissions" do
    subject(:ability) { described_class.new(admin) }

    it "grants full access" do
      expect(ability).to be_able_to(:manage, :all)
    end
  end
end
