module Admin
  class DashboardController < BaseController
    def show
      set_meta_tags(title: "Platform Admin Dashboard")
      @analytics = HostAnalyticsQuery.new(host: nil).call
      @users_count = User.count
      @recent_bookings = Booking.includes(:space, :customer).recent_first.limit(10)
    end
  end
end
