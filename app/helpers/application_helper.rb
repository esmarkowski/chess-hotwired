module ApplicationHelper
  def current_player_white?(game)
    return false unless current_user
    game.white_user_id == current_user.id
  end

  def current_player_black?(game)
    return false unless current_user
    game.black_user_id == current_user.id
  end

  def turn_text(game, position)
    side_to_move = position.side_to_move
    return "#{side_to_move.to_s.capitalize}'s turn" unless current_user

    if (side_to_move == :white && current_player_white?(game)) ||
       (side_to_move == :black && current_player_black?(game))
      "Your turn"
    else
      "#{side_to_move.to_s.capitalize}'s turn"
    end
  end

  def turn_indicator_data_attrs(game, position)
    base_attrs = {
      controller: "turn-indicator",
      turn_indicator_side_value: position.side_to_move.to_s
    }

    return base_attrs unless current_user

    base_attrs.merge(
      controller: "turn-indicator presence",
      presence_game_id_value: game.id,
      presence_user_id_value: current_user.id
    )
  end
end
