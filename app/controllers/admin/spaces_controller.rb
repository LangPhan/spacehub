module Admin
  class SpacesController < BaseController
    def index
      set_meta_tags(title: "Moderate Spaces")
      @pagy, @spaces = pagy(Space.includes(:host).order(created_at: :desc), limit: 15)
    end

    def update
      @space = Space.find_by!(slug: params.expect(:id))
      new_status = params[:status].to_s

      unless Space.statuses.key?(new_status)
        redirect_to admin_spaces_path, alert: "Invalid status."
        return
      end

      @space.update!(status: new_status)
      Rails.cache.delete("home:featured_spaces:v1")
      Rails.cache.delete("home:city_counts:v1")
      redirect_to admin_spaces_path, notice: "#{@space.name} status updated to #{new_status.humanize}."
    end
  end
end
