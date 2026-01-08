class PresenceChannel < ApplicationCable::Channel
  def subscribed
    @game_id = params[:game_id]
    stream_for "game_#{@game_id}"

    # Track this connection using Rails cache (Solid Cache)
    add_user_to_presence
    broadcast_presence
  end

  def unsubscribed
    # Remove presence when user disconnects
    @game_id ||= params[:game_id]
    remove_user_from_presence
    broadcast_presence
  end

  def appear(data)
    # Refresh presence on heartbeat
    @game_id ||= params[:game_id]
    add_user_to_presence
    broadcast_presence
  end

  private

  def cache_key
    "game:#{@game_id}:presence"
  end

  def add_user_to_presence
    return unless current_user

    user_ids = Rails.cache.read(cache_key) || []
    user_ids |= [ current_user.id ] # Add to set (union)
    Rails.cache.write(cache_key, user_ids, expires_in: 60.seconds)
  end

  def remove_user_from_presence
    return unless current_user

    user_ids = Rails.cache.read(cache_key) || []
    user_ids.delete(current_user.id)
    Rails.cache.write(cache_key, user_ids, expires_in: 60.seconds)
  end

  def broadcast_presence
    return unless @game_id

    user_ids = Rails.cache.read(cache_key) || []

    PresenceChannel.broadcast_to(
      "game_#{@game_id}",
      {
        online_count: user_ids.size,
        user_ids: user_ids
      }
    )
  end
end
