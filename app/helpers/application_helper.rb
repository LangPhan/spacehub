module ApplicationHelper
  include Pagy::Frontend

  def format_money(amount, currency = "SGD")
    "#{currency} #{number_with_precision(amount.to_d, precision: 2, delimiter: ',')}"
  end

  def booking_status_badge(status)
    case status.to_s
    when "confirmed" then "text-bg-success"
    when "pending" then "text-bg-warning"
    when "cancelled" then "text-bg-danger"
    when "completed" then "text-bg-primary"
    else "text-bg-secondary"
    end
  end

  def payment_status_badge(status)
    case status.to_s
    when "paid" then "text-bg-success"
    when "unpaid" then "text-bg-warning"
    when "refunded" then "text-bg-info"
    when "failed" then "text-bg-danger"
    else "text-bg-secondary"
    end
  end

  def space_json_ld(space)
    {
      "@context": "https://schema.org",
      "@type": "LocalBusiness",
      name: space.name,
      description: space.description,
      address: {
        "@type": "PostalAddress",
        streetAddress: space.address,
        addressLocality: space.city,
        addressCountry: space.country
      },
      geo: {
        "@type": "GeoCoordinates",
        latitude: space.latitude&.to_f,
        longitude: space.longitude&.to_f
      },
      priceRange: "#{space.currency} #{space.hourly_rate}/hr"
    }.to_json
  end
end
