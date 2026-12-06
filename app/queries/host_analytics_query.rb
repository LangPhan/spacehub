class HostAnalyticsQuery
  CACHE_TTL = 5.minutes

  def self.cache_key_for(host)
    host ? "analytics:v1:host:#{host.id}" : "analytics:v1:admin"
  end

  def self.bust_cache_for!(booking)
    Rails.cache.delete(cache_key_for(nil))
    Rails.cache.delete(cache_key_for(booking.space.host))
  end

  def initialize(host: nil)
    @host = host
  end

  def call
    Rails.cache.fetch(self.class.cache_key_for(@host), expires_in: CACHE_TTL) do
      compute_metrics
    end
  end

  private

  def compute_metrics
    {
      summary: build_summary,
      revenue_by_month: build_revenue_by_month,
      bookings_by_status: build_bookings_by_status,
      top_spaces_by_revenue: build_top_spaces_by_revenue,
      bookings_by_city: build_bookings_by_city
    }
  end

  def spaces_scope
    @host ? Space.where(host_id: @host.id) : Space.all
  end

  def bookings_scope
    @host ? Booking.joins(:space).where(spaces: { host_id: @host.id }) : Booking.all
  end

  def build_summary
    agg = bookings_scope.pick(
      Arel.sql("COALESCE(SUM(CASE WHEN bookings.payment_status = 1 THEN bookings.total_amount ELSE 0 END), 0)"),
      Arel.sql("COUNT(bookings.id)"),
      Arel.sql("COALESCE(SUM(CASE WHEN bookings.status = 1 THEN 1 ELSE 0 END), 0)")
    ) || [0, 0, 0]

    total_revenue, total_bookings, confirmed_bookings = agg
    {
      total_revenue: total_revenue.to_d.round(2),
      total_bookings: total_bookings.to_i,
      confirmed_bookings: confirmed_bookings.to_i,
      active_spaces: spaces_scope.published.count,
      average_rating: (spaces_scope.published.average(:average_rating) || 0).to_d.round(2)
    }
  end

  def build_revenue_by_month
    bookings_scope
      .where(payment_status: Booking.payment_statuses[:paid])
      .group_by_month(:created_at, last: 6, format: "%b %Y", time_zone: false)
      .sum(:total_amount)
  end

  def build_bookings_by_status
    bookings_scope
      .group("bookings.status")
      .count
      .transform_keys { |key| key.to_s.humanize }
  end

  def build_top_spaces_by_revenue
    spaces_scope
      .joins(:bookings)
      .where(bookings: { payment_status: Booking.payment_statuses[:paid] })
      .group("spaces.id", "spaces.name")
      .order(Arel.sql("SUM(bookings.total_amount) DESC"))
      .limit(6)
      .pluck("spaces.name", Arel.sql("SUM(bookings.total_amount)"))
      .to_h
  end

  def build_bookings_by_city
    bookings_scope
      .joins(:space)
      .group("spaces.city")
      .order(Arel.sql("COUNT(bookings.id) DESC"))
      .count
  end
end
