class Review < ApplicationRecord
  belongs_to :space
  belongs_to :user

  validates :rating, numericality: { only_integer: true, in: 1..5 }
  validates :comment, presence: true, length: { minimum: 10, maximum: 1000 }
  validates :user_id, uniqueness: { scope: :space_id, message: "has already reviewed this space" }

  after_commit :refresh_space_rating

  private

  def refresh_space_rating
    space.recalculate_average_rating!
  end
end
