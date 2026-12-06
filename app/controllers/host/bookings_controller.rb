module Host
  class BookingsController < BaseController
    def index
      set_meta_tags(title: "Host Reservations")
      scope = Booking.joins(:space)
                     .where(spaces: { host_id: current_user.id })
                     .includes(:space, :customer)
                     .recent_first
      @pagy, @bookings = pagy(scope, limit: 12)
    end

    def update
      @booking = Booking.includes(:space).find(params.expect(:id))
      authorize! :update, @booking

      new_status = params[:status].to_s
      unless %w[confirmed completed cancelled].include?(new_status)
        redirect_to host_bookings_path, alert: "Unsupported booking status update."
        return
      end

      if new_status == "cancelled"
        @booking.cancel!
      else
        @booking.update!(status: new_status)
      end

      HostAnalyticsQuery.bust_cache_for!(@booking)
      redirect_to host_bookings_path, notice: "Booking ##{@booking.id} updated to #{new_status.humanize}."
    end
  end
end
