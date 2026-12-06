class DailyAnalyticsDigestJob < ApplicationJob
  queue_as :low

  def perform
    admin_metrics = HostAnalyticsQuery.new.call
    Rails.logger.info(
      "[DailyAnalyticsDigestJob] Platform KPIs warmed: " \
      "revenue=#{admin_metrics[:summary][:total_revenue]}, " \
      "bookings=#{admin_metrics[:summary][:total_bookings]}"
    )
    admin_metrics
  end
end
