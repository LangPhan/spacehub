Geocoder.configure(
  timeout: 5,
  lookup: Rails.env.test? ? :test : :nominatim,
  units: :km,
  http_headers: { "User-Agent" => "SpaceHub/1.0 (engineering@spacehub.io)" }
)

Rails.application.config.after_initialize do
  Geocoder.configure(cache: Rails.cache) unless Rails.env.test?
end
