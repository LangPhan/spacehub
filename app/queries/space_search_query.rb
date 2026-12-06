class SpaceSearchQuery
  DEFAULT_RADIUS_KM = 15

  def initialize(relation = Space.published, params = {})
    @relation = relation
    @params = params.to_h.with_indifferent_access
  end

  def call
    scope = @relation.includes(:host, :amenities)
    scope = apply_keyword(scope)
    scope = apply_city(scope)
    scope = apply_category(scope)
    scope = apply_capacity(scope)
    scope = apply_budget(scope)
    scope = apply_amenities(scope)
    scope = apply_geolocation(scope)
    apply_sort(scope)
  end

  def nearby_active?
    @params[:lat].present? && @params[:lng].present?
  end

  private

  def apply_keyword(scope)
    term = @params[:q].to_s.strip
    return scope if term.blank?

    pattern = "%#{ActiveRecord::Base.sanitize_sql_like(term)}%"
    scope.where("spaces.name LIKE :q OR spaces.address LIKE :q OR spaces.city LIKE :q", q: pattern)
  end

  def apply_city(scope)
    city = @params[:city].to_s.strip
    return scope if city.blank? || city == "all"

    scope.where(city: city)
  end

  def apply_category(scope)
    category = @params[:category].to_s.strip
    return scope if category.blank? || category == "all"
    return scope unless Space.categories.key?(category)

    scope.where(category: Space.categories[category])
  end

  def apply_capacity(scope)
    cap = @params[:min_capacity].to_i
    return scope unless cap.positive?

    scope.where(spaces: { capacity: cap.. })
  end

  def apply_budget(scope)
    max_price = @params[:max_price].to_d
    return scope unless @params[:max_price].present? && max_price.positive?

    scope.where(spaces: { hourly_rate: ..max_price })
  end

  def apply_amenities(scope)
    ids = Array(@params[:amenity_ids]).compact_blank.map(&:to_i).uniq
    return scope if ids.empty?

    matching_space_ids = SpaceAmenity
                         .where(amenity_id: ids)
                         .group(:space_id)
                         .having("COUNT(DISTINCT amenity_id) = ?", ids.size)
                         .select(:space_id)

    scope.where(id: matching_space_ids)
  end

  def apply_geolocation(scope)
    return scope unless nearby_active?

    radius = @params[:radius].present? ? @params[:radius].to_f.clamp(1.0, 100.0) : DEFAULT_RADIUS_KM
    scope.near([@params[:lat].to_f, @params[:lng].to_f], radius, units: :km)
  end

  def apply_sort(scope)
    case @params[:sort].to_s
    when "price_asc"
      scope.reorder(hourly_rate: :asc)
    when "price_desc"
      scope.reorder(hourly_rate: :desc)
    when "rating"
      scope.reorder(average_rating: :desc, bookings_count: :desc)
    when "newest"
      scope.reorder(created_at: :desc)
    when "popular"
      scope.reorder(bookings_count: :desc, average_rating: :desc)
    else
      nearby_active? ? scope : scope.order(bookings_count: :desc, average_rating: :desc)
    end
  end
end
