module Api
  module V1
    class HealthController < BaseController
      def show
        db_ok = check_database
        redis_ok = check_redis
        healthy = db_ok && redis_ok

        render json: {
          status: healthy ? "ok" : "degraded",
          database: db_ok ? "ok" : "error",
          redis: redis_ok ? "ok" : "error",
          timestamp: Time.current.iso8601
        }, status: healthy ? :ok : :service_unavailable
      end

      private

      def check_database
        ActiveRecord::Base.connection.execute("SELECT 1")
        true
      rescue StandardError
        false
      end

      def check_redis
        redis = Redis.new(url: ENV.fetch("REDIS_URL", "redis://redis:6379/0"))
        redis.ping == "PONG"
      rescue StandardError
        false
      ensure
        redis&.close
      end
    end
  end
end
