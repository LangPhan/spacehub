class Booking < ApplicationRecord
  attr_accessor :allow_past_dates

  belongs_to :space, counter_cache: true
  belongs_to :customer, class_name: "User", inverse_of: :bookings

  enum :status, { pending: 0, confirmed: 1, cancelled: 2, completed: 3 }
  enum :payment_status, { unpaid: 0, paid: 1, refunded: 2, failed: 3 }

  before_validation :assign_pricing, if: -> { space.present? && start_time.present? && end_time.present? && subtotal.blank? }

  validates :start_time, :end_time, presence: true
  validates :guests_count, numericality: { only_integer: true, greater_than: 0 }
  validates :subtotal, :service_fee, :tax_amount, :total_amount, numericality: { greater_than_or_equal_to: 0 }

  validate :end_time_after_start_time
  validate :start_time_not_in_past, on: :create, unless: :allow_past_dates
  validate :guests_within_space_capacity
  validate :no_overlapping_active_bookings

  scope :active, -> { where(status: %i[pending confirmed]) }
  scope :overlapping, ->(start_t, end_t) { active.where("start_time < ? AND end_time > ?", end_t, start_t) }
  scope :stale_unpaid, -> { pending.unpaid.where(created_at: ...30.minutes.ago) }
  scope :recent_first, -> { order(created_at: :desc) }

  def duration_hours
    return 0 if start_time.blank? || end_time.blank?

    ((end_time - start_time) / 1.hour).round(2)
  end

  def cancellable?
    pending? || confirmed?
  end

  def cancel!
    transaction do
      update!(status: :cancelled, payment_status: paid? ? :refunded : payment_status)
    end
  end

  private

  def assign_pricing
    pricing = Bookings::PricingCalculator.new(
      space: space,
      start_time: start_time,
      end_time: end_time,
      guests_count: guests_count
    ).calculate
    self.subtotal = pricing.subtotal
    self.service_fee = pricing.service_fee
    self.tax_amount = pricing.tax_amount
    self.total_amount = pricing.total_amount
  end

  def end_time_after_start_time
    return if start_time.blank? || end_time.blank?

    if end_time <= start_time
      errors.add(:end_time, "must be after start time")
    elsif duration_hours < 1
      errors.add(:end_time, "minimum booking duration is 1 hour")
    elsif duration_hours > 12
      errors.add(:end_time, "maximum single booking duration is 12 hours")
    end
  end

  def start_time_not_in_past
    return if start_time.blank?

    errors.add(:start_time, "cannot be in the past") if start_time < 5.minutes.ago
  end

  def guests_within_space_capacity
    return if space.blank? || guests_count.blank?

    errors.add(:guests_count, "exceeds space capacity of #{space.capacity}") if guests_count > space.capacity
  end

  def no_overlapping_active_bookings
    return if space.blank? || start_time.blank? || end_time.blank?
    return unless pending? || confirmed?

    conflict = Booking.where(space_id: space_id)
                      .where.not(id: id)
                      .overlapping(start_time, end_time)
                      .exists?

    errors.add(:base, "Selected time slot overlaps with an existing booking") if conflict
  end
end
