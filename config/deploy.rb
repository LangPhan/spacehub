lock "~> 3.19.0"

set :application, "spacehub"
set :repo_url, "git@github.com:LangPhan/spacehub.git"
set :branch, ENV.fetch("DEPLOY_BRANCH", "main")
set :deploy_to, "/var/www/spacehub"

set :rbenv_type, :user
set :rbenv_ruby, "3.3.14"

append :linked_files, ".env", "config/master.key"
append :linked_dirs, "log", "tmp/pids", "tmp/cache", "tmp/sockets", "public/uploads", "public/assets"

set :keep_releases, 5
set :puma_threads, [4, 16]
set :puma_workers, 2
set :puma_bind, "unix://#{shared_path}/tmp/sockets/puma.sock"
set :puma_state, "#{shared_path}/tmp/pids/puma.state"
set :puma_pid, "#{shared_path}/tmp/pids/puma.pid"
set :puma_preload_app, true
set :puma_init_active_record, true

set :sidekiq_config, -> { File.join(current_path, "config", "sidekiq.yml") }
