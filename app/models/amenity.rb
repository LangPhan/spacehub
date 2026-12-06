class Amenity < ApplicationRecord
  has_many :space_amenities, dependent: :destroy
  has_many :spaces, through: :space_amenities

  validates :name, presence: true, uniqueness: true
  validates :icon, presence: true
end
