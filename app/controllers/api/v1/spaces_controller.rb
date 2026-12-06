module Api
  module V1
    class SpacesController < BaseController
      include Paginatable

      def index
        filter_params = params.permit(:q, :city, :category, :min_capacity, :max_price, :lat, :lng, :radius, :sort, amenity_ids: [])
        scope = SpaceSearchQuery.new(Space.published, filter_params).call
        limit = (params[:per_page] || 9).to_i.clamp(1, 30)
        pagy_obj, spaces = pagy_with_having_support(scope, limit: limit)

        render json: {
          data: spaces.map { |space| SpaceSerializer.new(space).as_json },
          meta: pagination_meta(pagy_obj)
        }
      end

      def show
        space = Space.includes(:host, :amenities).find_by!(slug: params.expect(:slug))
        authorize! :read, space

        render json: {
          data: SpaceSerializer.new(space, include_details: true).as_json
        }
      end

      def price_preview
        space = Space.published.find_by!(slug: params.expect(:slug))
        result = Bookings::PricingCalculator.new(
          space: space,
          start_time: params[:start_time],
          end_time: params[:end_time],
          guests_count: params[:guests_count] || 1
        ).calculate

        render json: {
          available: result.available?,
          hours: result.hours,
          hourly_rate: result.hourly_rate.to_f,
          subtotal: result.subtotal.to_f,
          service_fee: result.service_fee.to_f,
          tax_amount: result.tax_amount.to_f,
          total_amount: result.total_amount.to_f,
          currency: result.currency,
          errors: result.errors
        }
      end
    end
  end
end
