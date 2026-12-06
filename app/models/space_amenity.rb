class SpaceAmenity < ApplicationRecord
  belongs_to :space
  belongs_to :amenity

  validates :amenity_id, uniqueness: { scope: :space_id }
end
