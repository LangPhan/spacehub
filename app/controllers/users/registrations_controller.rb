module Users
  class RegistrationsController < Devise::RegistrationsController
    before_action :configure_sign_up_params, only: [:create]
    before_action :configure_account_update_params, only: [:update]

    protected

    def build_resource(hash = {})
      super
      return unless action_name == "create"

      requested_type = params.dig(:user, :account_type).to_s
      resource.role = requested_type == "host" ? :host : :customer
    end

    def configure_sign_up_params
      devise_parameter_sanitizer.permit(:sign_up, keys: %i[full_name phone])
    end

    def configure_account_update_params
      devise_parameter_sanitizer.permit(:account_update, keys: %i[full_name phone])
    end
  end
end
