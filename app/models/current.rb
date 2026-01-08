# Current attributes following Rails conventions
# Provides request-scoped context for user, game, and player
class Current < ActiveSupport::CurrentAttributes
  attribute :user, :game

  # Returns a Player decorator wrapping the current user in the context of the current game
  # Returns nil if user or game is not set
  def player
    return nil unless user && game

    @player ||= Player.new(user: user, game: game)
  end

  # Resets the cached player when attributes are reset
  def reset
    @player = nil
    super
  end
end
