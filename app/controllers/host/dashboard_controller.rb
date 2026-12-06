module Host
  class DashboardController < BaseController
    def show
      set_meta_tags(title: "Host Analytics Dashboard")
      @analytics = HostAnalyticsQuery.new(host: current_user).call
      @recent_bookings = Booking.joins(:space)
                                .where(spaces: { host_id: current_user.id })
                                .includes(:space, :customer)
                                .recent_first
                                .limit(8)
    end
  end
end
