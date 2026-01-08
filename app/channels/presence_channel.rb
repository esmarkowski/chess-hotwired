class PresenceChannel < ApplicationCable::Channel
  def subscribed
    @game_id = params[:game_id]
    stream_for "game_#{@game_id}"

    # Track this connection
    redis_key = "game:#{@game_id}:presence"
    REDIS.sadd(redis_key, current_user.id) if current_user
    REDIS.expire(redis_key, 60) # Expire after 60 seconds of inactivity

    broadcast_presence
  end

  def unsubscribed
    # Remove presence when user disconnects
    @game_id ||= params[:game_id]
    redis_key = "game:#{@game_id}:presence"
    REDIS.srem(redis_key, current_user.id) if current_user

    broadcast_presence
  end

  def appear(data)
    # Refresh presence on heartbeat
    @game_id ||= params[:game_id]
    redis_key = "game:#{@game_id}:presence"
    REDIS.sadd(redis_key, current_user.id) if current_user
    REDIS.expire(redis_key, 60)

    broadcast_presence
  end

  private

  def broadcast_presence
    return unless @game_id

    redis_key = "game:#{@game_id}:presence"
    user_ids = REDIS.smembers(redis_key).map(&:to_i)

    PresenceChannel.broadcast_to(
      "game_#{@game_id}",
      {
        online_count: user_ids.size,
        user_ids: user_ids
      }
    )
  end
end
