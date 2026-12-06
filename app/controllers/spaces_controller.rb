class SpacesController < ApplicationController
  include Paginatable

  def index
    set_meta_tags(
      title: "Explore Workspaces & Event Venues",
      description: "Filter coworking desks, meeting rooms, and studios by city, capacity, amenities, and proximity."
    )

    @filter_params = params.permit(:q, :city, :category, :min_capacity, :max_price, :lat, :lng, :radius, :sort, amenity_ids: [])
    scope = SpaceSearchQuery.new(Space.published, @filter_params).call
    @pagy, @spaces = pagy_with_having_support(scope, limit: 9)
    @amenities = Amenity.order(:name)
    @cities = Space.published.distinct.order(:city).pluck(:city)
    @serialized_spaces = @spaces.map { |space| SpaceSerializer.new(space).as_json }
    @pagination_meta = {
      count: @pagy.count,
      page: @pagy.page,
      limit: @pagy.limit,
      pages: @pagy.pages,
      prev: @pagy.prev,
      next: @pagy.next
    }
  end

  def show
    @space = Space.includes(:host, :amenities, reviews: :user).find_by!(slug: params.expect(:slug))
    authorize! :read, @space

    set_meta_tags(
      title: "#{@space.name} in #{@space.city}",
      description: @space.description.to_s.truncate(155),
      og_type: "place"
    )

    @reviews = @space.reviews.order(created_at: :desc)
    @review = Review.new
  end
end
