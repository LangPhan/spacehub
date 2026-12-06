module Host
  class SpacesController < BaseController
    before_action :set_space, only: %i[edit update destroy]

    def index
      set_meta_tags(title: "Manage My Spaces")
      scope = current_user.hosted_spaces.includes(:amenities).order(created_at: :desc)
      @pagy, @spaces = pagy(scope, limit: 10)
    end

    def new
      set_meta_tags(title: "List a New Space")
      @space = current_user.hosted_spaces.new(currency: "SGD", country: "Singapore")
      @amenities = Amenity.order(:name)
    end

    def edit
      set_meta_tags(title: "Edit #{@space.name}")
      @amenities = Amenity.order(:name)
    end

    def create
      @space = current_user.hosted_spaces.new(space_params)
      authorize! :create, @space

      if @space.save
        bust_home_caches
        redirect_to host_spaces_path, notice: "#{@space.name} created successfully."
      else
        @amenities = Amenity.order(:name)
        render :new, status: :unprocessable_content
      end
    end

    def update
      if @space.update(space_params)
        bust_home_caches
        redirect_to host_spaces_path, notice: "#{@space.name} updated successfully."
      else
        @amenities = Amenity.order(:name)
        render :edit, status: :unprocessable_content
      end
    end

    def destroy
      @space.destroy!
      bust_home_caches
      redirect_to host_spaces_path, notice: "Space removed."
    end

    private

    def set_space
      @space = Space.find_by!(slug: params.expect(:slug))
      authorize! :manage, @space
    end

    def bust_home_caches
      Rails.cache.delete("home:featured_spaces:v1")
      Rails.cache.delete("home:city_counts:v1")
      Rails.cache.delete(HostAnalyticsQuery.cache_key_for(current_user))
      Rails.cache.delete(HostAnalyticsQuery.cache_key_for(nil))
    end

    def space_params
      params.expect(
        space: [:name, :description, :category, :capacity, :hourly_rate, :currency,
                :address, :city, :country, :latitude, :longitude, :cover_image, :status,
                { amenity_ids: [] }]
      )
    end
  end
end
