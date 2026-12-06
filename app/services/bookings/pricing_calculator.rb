module Bookings
  class PricingCalculator
    SERVICE_FEE_RATE = BigDecimal("0.10")
    TAX_RATE = BigDecimal("0.09")

    Result = Struct.new(
      :hours,
      :hourly_rate,
      :subtotal,
      :service_fee,
      :tax_amount,
      :total_amount,
      :currency,
      :available,
      :errors,
      keyword_init: true
    ) do
      def available?
        available
      end
    end

    def initialize(space:, start_time:, end_time:, guests_count: 1)
      @space = space
      @start_time = parse_time(start_time)
      @end_time = parse_time(end_time)
      @guests_count = guests_count.to_i
    end

    def calculate
      errors = validate_inputs
      hours = compute_hours
      hourly_rate = @space.hourly_rate.to_d
      subtotal = (hourly_rate * hours).round(2)
      service_fee = (subtotal * SERVICE_FEE_RATE).round(2)
      tax_amount = ((subtotal + service_fee) * TAX_RATE).round(2)
      total_amount = (subtotal + service_fee + tax_amount).round(2)
      available = errors.empty? && !slot_overlaps?
      errors << "Selected time slot is already booked." if errors.empty? && !available

      Result.new(
        hours: hours.to_f.round(2),
        hourly_rate: hourly_rate,
        subtotal: subtotal,
        service_fee: service_fee,
        tax_amount: tax_amount,
        total_amount: total_amount,
        currency: @space.currency,
        available: available,
        errors: errors
      )
    end

    private

    def parse_time(value)
      return value if value.is_a?(Time) || value.is_a?(ActiveSupport::TimeWithZone)
      return nil if value.blank?

      Time.zone.parse(value.to_s)
    rescue ArgumentError
      nil
    end

    def compute_hours
      return BigDecimal("0") if @start_time.blank? || @end_time.blank? || @end_time <= @start_time

      ((@end_time - @start_time).to_d / 3600).round(2)
    end

    def validate_inputs
      issues = []
      if @start_time.blank? || @end_time.blank?
        issues << "Valid start and end times are required."
        return issues
      end

      validate_duration(issues)
      issues << "Start time cannot be in the past." if @start_time < 5.minutes.ago
      issues << "Guests must be between 1 and #{@space.capacity}." if @guests_count < 1 || @guests_count > @space.capacity
      issues
    end

    def validate_duration(issues)
      hours = compute_hours
      issues << "End time must be after start time." if @end_time <= @start_time
      issues << "Minimum booking duration is 1 hour." if hours.positive? && hours < 1
      issues << "Maximum single booking duration is 12 hours." if hours > 12
    end

    def slot_overlaps?
      return false if @start_time.blank? || @end_time.blank?

      @space.bookings.overlapping(@start_time, @end_time).exists?
    end
  end
end
