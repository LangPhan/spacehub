require "rails_helper"

RSpec.describe HostAnalyticsQuery do
  let(:host) { create(:user, :host) }
  let(:other_host) { create(:user, :host) }
  let(:sg_space) { create(:space, host: host, city: "Singapore", hourly_rate: 100) }
  let(:hn_space) { create(:space, :hanoi, host: other_host, hourly_rate: 50) }

  before do
    Rails.cache.clear
    create(
      :booking,
      :confirmed_paid,
      space: sg_space,
      start_time: 2.days.from_now.change(hour: 9, min: 0),
      end_time: 2.days.from_now.change(hour: 11, min: 0)
    )
    create(
      :booking,
      :confirmed_paid,
      space: hn_space,
      start_time: 3.days.from_now.change(hour: 9, min: 0),
      end_time: 3.days.from_now.change(hour: 11, min: 0)
    )
  end

  it "scopes revenue and bookings to a specific host" do
    result = described_class.new(host: host).call

    expect(result[:summary][:total_bookings]).to eq(1)
    expect(result[:summary][:total_revenue]).to eq(BigDecimal("239.80"))
    expect(result[:bookings_by_city]).to eq("Singapore" => 1)
  end

  it "aggregates across all hosts when host is nil (Admin)" do
    result = described_class.new(host: nil).call

    expect(result[:summary][:total_bookings]).to eq(2)
    expect(result[:bookings_by_city].keys).to contain_exactly("Singapore", "Hanoi")
  end
end
