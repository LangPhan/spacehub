server ENV.fetch("PRODUCTION_HOST", "sg-prod.spacehub.io"), user: "deploy", roles: %w[app db web]

set :rails_env, "production"
set :branch, "main"
