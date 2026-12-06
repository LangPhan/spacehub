module Api
  module V1
    class BaseController < ActionController::Base
      include Pagy::Backend

      protect_from_forgery with: :exception
      skip_before_action :verify_authenticity_token, if: :bearer_token_present?

      rescue_from CanCan::AccessDenied do |exception|
        render json: { error: exception.message }, status: :forbidden
      end

      rescue_from ActiveRecord::RecordNotFound do
        render json: { error: "Resource not found" }, status: :not_found
      end

      rescue_from ActionController::ParameterMissing do |exception|
        render json: { error: exception.message }, status: :bad_request
      end

      private

      def bearer_token_present?
        bearer_token.present?
      end

      def bearer_token
        auth = request.headers["Authorization"].to_s
        auth.start_with?("Bearer ") ? auth.delete_prefix("Bearer ").strip : nil
      end

      def current_api_user
        @current_api_user ||= if bearer_token.present?
                                User.find_by(api_token: bearer_token)
                              else
                                current_user
                              end
      end

      def current_ability
        @current_ability ||= Ability.new(current_api_user)
      end

      def authenticate_api_user!
        return if current_api_user.present?

        render json: { error: "Unauthorized. Provide a valid session or Bearer token." }, status: :unauthorized
      end

      def pagination_meta(pagy_obj)
        {
          count: pagy_obj.count,
          page: pagy_obj.page,
          limit: pagy_obj.limit,
          pages: pagy_obj.pages,
          prev: pagy_obj.prev,
          next: pagy_obj.next
        }
      end
    end
  end
end
