require "rails_helper"

RSpec.describe User, type: :model do
  describe "associations" do
    it { is_expected.to have_many(:hosted_spaces).dependent(:destroy) }
    it { is_expected.to have_many(:bookings).dependent(:destroy) }
    it { is_expected.to have_many(:reviews).dependent(:destroy) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:full_name) }
    it { is_expected.to validate_length_of(:full_name).is_at_least(2).is_at_most(100) }
  end

  describe "api_token generation" do
    it "automatically generates an api_token on create" do
      user = create(:user)
      expect(user.api_token).to be_present
      expect(user.api_token.length).to eq(48)
    end
  end
end
