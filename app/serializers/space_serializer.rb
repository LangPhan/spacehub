class SpaceSerializer
  def initialize(space, include_details: false)
    @space = space
    @include_details = include_details
  end

  def as_json(*)
    data = {
      id: @space.id,
      name: @space.name,
      slug: @space.slug,
      category: @space.category,
      category_label: @space.category_label,
      capacity: @space.capacity,
      hourly_rate: @space.hourly_rate.to_f,
      currency: @space.currency,
      address: @space.address,
      city: @space.city,
      country: @space.country,
      latitude: @space.latitude&.to_f,
      longitude: @space.longitude&.to_f,
      image_url: @space.image_url(:card),
      status: @space.status,
      bookings_count: @space.bookings_count,
      average_rating: @space.average_rating.to_f,
      distance_km: (@space.respond_to?(:distance) && @space.distance.present? ? @space.distance.to_f.round(2) : nil),
      host_name: @space.host.full_name,
      amenities: @space.amenities.map { |a| { id: a.id, name: a.name, icon: a.icon } },
      url: "/spaces/#{@space.slug}"
    }

    if @include_details
      data[:description] = @space.description
      data[:hero_image_url] = @space.image_url(:hero)
    end

    data
  end
end
