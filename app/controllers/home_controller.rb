class HomeController < ApplicationController
  def index
    set_meta_tags(
      title: "Coworking & Event Spaces in Singapore & Vietnam",
      description: "Discover and book curated coworking desks, boardrooms, " \
                   "studios, and event halls across Singapore and Vietnam."
    )

    @featured_spaces = Rails.cache.fetch("home:featured_spaces:v1", expires_in: 5.minutes) do
      Space.featured.includes(:host, :amenities).limit(6).to_a
    end

    @city_counts = Rails.cache.fetch("home:city_counts:v1", expires_in: 10.minutes) do
      Space.published.group(:city).order(Arel.sql("COUNT(*) DESC")).count
    end

    @stats = {
      spaces_count: Space.published.count,
      cities_count: @city_counts.size,
      bookings_count: Booking.confirmed.count + Booking.completed.count
    }
  end
end
