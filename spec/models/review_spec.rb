require "rails_helper"

RSpec.describe Review, type: :model do
  describe "average rating callback" do
    it "recalculates the space average_rating when reviews are created or destroyed" do
      space = create(:space)
      first = create(:review, space: space, rating: 5)
      create(:review, space: space, rating: 3)

      expect(space.reload.average_rating).to eq(BigDecimal("4.00"))

      first.destroy!
      expect(space.reload.average_rating).to eq(BigDecimal("3.00"))
    end
  end
end
