require "rails_helper"

RSpec.describe SpaceSearchQuery do
  let!(:wifi) { create(:amenity, name: "Fiber Wi-Fi") }
  let!(:projector) { create(:amenity, name: "4K Projector") }

  let!(:marina_space) do
    create(
      :space,
      name: "Marina Loft",
      city: "Singapore",
      capacity: 20,
      hourly_rate: 120,
      latitude: 1.2809,
      longitude: 103.8545,
      amenities: [wifi, projector]
    )
  end

  let!(:orchard_space) do
    create(
      :space,
      name: "Orchard Desk",
      city: "Singapore",
      capacity: 6,
      hourly_rate: 45,
      latitude: 1.3048,
      longitude: 103.8318,
      amenities: [wifi]
    )
  end

  let!(:hanoi_space) do
    create(:space, :hanoi, name: "Hanoi Boardroom", capacity: 12, hourly_rate: 60, amenities: [projector])
  end

  it "filters by city, min_capacity, and max_price" do
    results = described_class.new(Space.published, city: "Singapore", min_capacity: 10, max_price: 150).call
    expect(results).to contain_exactly(marina_space)
  end

  it "requires ALL selected amenities via HAVING COUNT(DISTINCT)" do
    results = described_class.new(Space.published, amenity_ids: [wifi.id, projector.id]).call
    expect(results).to contain_exactly(marina_space)
  end

  it "filters by geographic proximity within radius km" do
    results = described_class.new(Space.published, lat: 1.2834, lng: 103.8607, radius: 5).call
    expect(results).to include(marina_space, orchard_space)
    expect(results).not_to include(hanoi_space)
  end
end
