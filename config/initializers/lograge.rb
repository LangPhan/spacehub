Rails.application.configure do
  config.lograge.enabled = Rails.env.production? || ENV["LOGRAGE_ENABLED"] == "true"
  config.lograge.formatter = Lograge::Formatters::Json.new

  config.lograge.custom_options = lambda do |event|
    ignored = %w[controller action format id]
    {
      request_id: event.payload[:request_id],
      user_id: event.payload[:user_id],
      remote_ip: event.payload[:remote_ip],
      params: event.payload[:params]&.except(*ignored),
      time: Time.current.iso8601
    }.compact
  end
end
