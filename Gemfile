source "https://rubygems.org"

ruby "3.3.14"

# Core Rails Stack
gem "cssbundling-rails"
gem "jsbundling-rails"
gem "mysql2", "~> 0.5.6"
gem "propshaft"
gem "puma", "~> 6.4"
gem "rails", "~> 8.1.4"
gem "turbo-rails"

# Authentication & Authorization
gem "cancancan", "~> 3.6"
gem "devise", "~> 5.0"

# JD Ecosystem Gems
gem "carrierwave", "~> 3.0"
gem "chartkick", "~> 5.0"
gem "connection_pool", "~> 2.4"
gem "fog-aws", "~> 3.25"
gem "geocoder", "~> 1.8"
gem "groupdate", "~> 6.5"
gem "json", "~> 2.7"
gem "lograge", "~> 0.14"
gem "mini_magick", ">= 4.12"
gem "pagy", "~> 9.3"
gem "redis", "~> 5.3"
gem "rexml"
gem "sidekiq", "~> 7.3"
gem "stripe", "~> 13.0"

group :development do
  gem "brakeman", require: false
  gem "bullet"
  gem "capistrano", "~> 3.19", require: false
  gem "capistrano3-puma", ">= 6.0", require: false
  gem "capistrano-rails", "~> 1.6", require: false
  gem "capistrano-rbenv", "~> 2.2", require: false
  gem "capistrano-sidekiq", require: false
  gem "rubocop-rails", require: false
  gem "rubocop-rspec", require: false
end

group :development, :test do
  gem "factory_bot_rails"
  gem "faker"
  gem "rspec-rails", "~> 8.0"
  gem "shoulda-matchers", "~> 8.0"
  gem "simplecov", require: false
  gem "webmock"
end
