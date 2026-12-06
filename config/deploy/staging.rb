server ENV.fetch("STAGING_HOST", "staging.spacehub.io"), user: "deploy", roles: %w[app db web]

set :rails_env, "staging"
set :branch, ENV.fetch("DEPLOY_BRANCH", "develop")
