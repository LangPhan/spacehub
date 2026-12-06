module Api
  module V1
    class BookingsController < BaseController
      before_action :authenticate_api_user!

      def index
        scope = current_api_user.bookings.includes(:space).recent_first
        pagy_obj, bookings = pagy(scope, limit: 12)

        render json: {
          data: bookings.map { |booking| BookingSerializer.new(booking).as_json },
          meta: pagination_meta(pagy_obj)
        }
      end

      def create
        authorize! :create, Booking
        space = Space.published.find_by!(slug: booking_params[:space_slug])

        result = Bookings::CreateService.new(
          space: space,
          customer: current_api_user,
          params: booking_params
        ).call

        if result.success?
          render json: { data: BookingSerializer.new(result.booking).as_json }, status: :created
        else
          render json: { errors: result.errors }, status: :unprocessable_content
        end
      end

      def cancel
        booking = Booking.includes(:space).find(params[:id])
        authorize! :cancel, booking

        unless booking.cancellable?
          render json: { error: "Booking cannot be cancelled." }, status: :unprocessable_content
          return
        end

        booking.cancel!
        HostAnalyticsQuery.bust_cache_for!(booking)
        render json: { data: BookingSerializer.new(booking).as_json }
      end

      private

      def booking_params
        params.require(:booking).permit(:space_slug, :start_time, :end_time, :guests_count, :notes)
      end
    end
  end
end
