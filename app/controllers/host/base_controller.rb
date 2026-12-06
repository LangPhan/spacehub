module Host
  class BaseController < ApplicationController
    before_action :authenticate_user!
    before_action :require_host_access!

    private

    def require_host_access!
      authorize! :read, :host_dashboard
    end
  end
end
