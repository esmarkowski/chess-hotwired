# Player decorator wraps a User with game context
# Provides game-specific methods for checking player state and capabilities
class Player
  attr_reader :user, :game

  def initialize(user:, game:)
    @user = user
    @game = game
  end

  # Returns true if this player is playing white
  def white?
    game.white_user_id == user.id
  end

  # Returns true if this player is playing black
  def black?
    game.black_user_id == user.id
  end

  # Returns :white, :black, or nil
  # For solo games, returns the side that's currently to move
  def side
    # In solo games, the player controls both sides, so return the active side
    if game.solo?
      position = Chess::Position.from_fen(game.fen)
      return position.side_to_move
    end

    return :white if white?
    return :black if black?

    nil
  end

  # Returns true if it's this player's turn
  # For solo games (white_user == black_user), always returns true since they control both sides
  def turn?
    return false unless side

    # For solo games, player can always move (as whichever side is to move)
    return true if game.solo?

    position = Chess::Position.from_fen(game.fen)
    position.side_to_move == side
  end

  # Returns true if this player can make a move right now
  # Combines side check and turn check
  def can_move?
    side.present? && turn? && game.in_play?
  end

  # Delegate other methods to user
  def method_missing(method_name, *args, &block)
    if user.respond_to?(method_name)
      user.public_send(method_name, *args, &block)
    else
      super
    end
  end

  def respond_to_missing?(method_name, include_private = false)
    user.respond_to?(method_name, include_private) || super
  end
end
