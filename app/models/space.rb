class Space < ApplicationRecord
  belongs_to :host, class_name: "User", inverse_of: :hosted_spaces
  has_many :bookings, dependent: :destroy
  has_many :reviews, dependent: :destroy
  has_many :space_amenities, dependent: :destroy
  has_many :amenities, through: :space_amenities

  enum :category, { coworking: 0, meeting_room: 1, event_hall: 2, studio: 3 }
  enum :status, { draft: 0, published: 1, archived: 2 }

  mount_uploader :cover_image, SpaceImageUploader

  geocoded_by :full_address
  before_validation :assign_slug
  after_validation :geocode, if: :should_geocode?

  validates :name, presence: true, length: { minimum: 3, maximum: 140 }
  validates :slug, presence: true, uniqueness: true
  validates :address, :city, :country, presence: true
  validates :capacity, numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: 1000 }
  validates :hourly_rate, numericality: { greater_than: 0, less_than_or_equal_to: 50_000 }
  validates :currency, inclusion: { in: %w[SGD USD VND] }

  scope :published, -> { where(status: :published) }
  scope :by_city, ->(city) { where(city: city) if city.present? }
  scope :with_min_capacity, ->(cap) { where(capacity: cap.to_i..) if cap.present? }
  scope :within_budget, ->(max_rate) { where(hourly_rate: ..max_rate.to_d) if max_rate.present? }
  scope :featured, -> { published.order(bookings_count: :desc, average_rating: :desc) }

  def to_param
    slug
  end

  def full_address
    [address, city, country].compact.join(", ")
  end

  def category_label
    I18n.t("spaces.categories.#{category}", default: category.humanize)
  end

  def image_url(version = :card)
    return "/images/space-placeholder.svg" if cover_image.blank?

    cover_image.public_send(version).url
  end

  def recalculate_average_rating!
    avg = reviews.average(:rating)&.round(2) || 0.0
    update_column(:average_rating, avg)
  end

  private

  def should_geocode?
    !coords_supplied? && (address_changed? || latitude.blank? || longitude.blank?)
  end

  def address_changed?
    will_save_change_to_address? || will_save_change_to_city? || will_save_change_to_country?
  end

  def coords_supplied?
    will_save_change_to_latitude? && will_save_change_to_longitude? &&
      latitude.present? && longitude.present?
  end

  def assign_slug
    return if name.blank?
    return if slug.present? && !will_save_change_to_name?

    base = name.parameterize
    candidate = base
    counter = 2
    while Space.where.not(id: id).exists?(slug: candidate)
      candidate = "#{base}-#{counter}"
      counter += 1
    end
    self.slug = candidate
  end
end
