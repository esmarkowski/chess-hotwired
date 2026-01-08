module ApplicationHelper
  # Pagy::Frontend is now integrated in v43, no include needed

  def turn_text(game, position)
    side_to_move = position.side_to_move

    # For solo games, always show which side's turn it is
    return "#{side_to_move.to_s.capitalize}'s turn" if game.solo?

    # For non-solo games, show "Your turn" only if it's the current player's turn
    player = Current.player
    if player&.turn?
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
