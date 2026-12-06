class ApplicationController < ActionController::Base
  include Pagy::Backend

  protect_from_forgery with: :exception

  before_action :set_default_meta_tags

  rescue_from CanCan::AccessDenied do |exception|
    respond_to do |format|
      format.html { redirect_back_or_to(root_path, alert: exception.message) }
      format.json { render json: { error: exception.message }, status: :forbidden }
    end
  end

  rescue_from ActiveRecord::RecordNotFound do
    respond_to do |format|
      format.html { redirect_to root_path, alert: "The requested resource could not be found." }
      format.json { render json: { error: "Resource not found" }, status: :not_found }
    end
  end

  protected

  def append_info_to_payload(payload)
    super
    payload[:request_id] = request.request_id
    payload[:remote_ip] = request.remote_ip
    payload[:user_id] = current_user&.id
  end

  def set_meta_tags(title: nil, description: nil, og_type: "website")
    @meta_title = title.present? ? "#{title} | SpaceHub" : "SpaceHub | Curated Coworking & Event Spaces"
    @meta_description = description.presence || I18n.t("tagline")
    @meta_og_type = og_type
  end

  private

  def set_default_meta_tags
    set_meta_tags
  end
end
