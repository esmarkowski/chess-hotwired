require "redis"

REDIS = Redis.new(
  url: ENV.fetch("REDIS_URL", "redis://localhost:6379/1"),
  reconnect_attempts: 3
)
