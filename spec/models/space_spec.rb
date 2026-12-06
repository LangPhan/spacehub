require "rails_helper"

RSpec.describe Space, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:host).class_name("User") }
    it { is_expected.to have_many(:bookings).dependent(:destroy) }
    it { is_expected.to have_many(:reviews).dependent(:destroy) }
    it { is_expected.to have_many(:amenities).through(:space_amenities) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:address) }
    it { is_expected.to validate_presence_of(:city) }
    it { is_expected.to validate_numericality_of(:capacity).is_greater_than(0) }
    it { is_expected.to validate_numericality_of(:hourly_rate).is_greater_than(0) }
  end

  describe "slug generation" do
    it "generates unique SEO-friendly slugs" do
      first = create(:space, name: "Raffles Executive Suite")
      second = create(:space, name: "Raffles Executive Suite")

      expect(first.slug).to eq("raffles-executive-suite")
      expect(second.slug).to eq("raffles-executive-suite-2")
      expect(first.to_param).to eq(first.slug)
    end
  end
end
