module Games
  class BroadcastGameUpdateJob < ApplicationJob
    queue_as :default

    def perform(game_id, move_uci = nil, previous_move_uci = nil)
      game = Game.find_by(id: game_id)
      return unless game

      position = Chess::Position.from_fen(game.fen)

      broadcast_turn_indicator(game, position)

      if move_uci && move_uci.length >= 4
        update_changed_squares(game, position, move_uci, previous_move_uci)
      else
        broadcast_entire_board(game, position, move_uci)
      end

      broadcast_moves_list(game)
    end

    private

    def broadcast_turn_indicator(game, position)
      Turbo::StreamsChannel.broadcast_replace_to(
        game,
        target: ActionView::RecordIdentifier.dom_id(game, :turn),
        html: ApplicationController.render(
          partial: "games/turn_indicator",
          locals: { game: game, position: position }
        )
      )
    end

    def update_changed_squares(game, position, move_uci, previous_move_uci)
      from_sq, to_sq = move_uci[0..1], move_uci[2..3]

      # Get the move record to check for castling
      move_record = game.move_records.find_by(uci: move_uci)

      # Clear previous move animation
      clear_previous_animation(game, position, previous_move_uci, from_sq, to_sq) if previous_move_uci

      # Update from and to squares
      broadcast_square(game, position, from_sq, nil, false)
      broadcast_square(game, position, to_sq, position.piece_at(to_sq), true)

      # Handle castling - animate rook movement too
      if move_record&.castling_side.present?
        rook_squares = Chess::Rules::Castling.rook_move_for_castle(from: from_sq, to: to_sq)
        if rook_squares
          rook_from, rook_to = rook_squares
          broadcast_square(game, position, rook_from, nil, false)
          broadcast_square(game, position, rook_to, position.piece_at(rook_to), true)
        end
      end

      # Handle check state changes
      update_king_squares(game, position, previous_move_uci)
    end

    def clear_previous_animation(game, position, previous_move_uci, current_from, current_to)
      return unless previous_move_uci.length >= 4

      prev_to_sq = previous_move_uci[2..3]
      return if [ current_from, current_to ].include?(prev_to_sq)

      broadcast_square(game, position, prev_to_sq, position.piece_at(prev_to_sq), false)
    end

    def update_king_squares(game, position, previous_move_uci)
      # Clear previous check indicator if no longer in check
      if previous_check_cleared?(game, previous_move_uci)
        prev_position = get_previous_position(game)
        if prev_position
          king_sq = prev_position.find_king(prev_position.side_to_move)
          broadcast_square(game, position, king_sq, position.piece_at(king_sq), false) if king_sq
        end
      end

      # Add check indicator if currently in check
      if game.check?
        king_sq = position.find_king(position.side_to_move)
        broadcast_square(game, position, king_sq, position.piece_at(king_sq), false) if king_sq
      end
    end

    def previous_check_cleared?(game, previous_move_uci)
      return false unless previous_move_uci
      return false if game.check?

      prev_position = get_previous_position(game)
      prev_position && prev_position.game_status == "check"
    end

    def get_previous_position(game)
      fen = game.move_records.order(:created_at).offset([ game.move_records.count - 2, 0 ].max).first&.fen_after
      fen ? Chess::Position.from_fen(fen) : nil
    end

    def broadcast_square(game, position, sq, piece, animate)
      Turbo::StreamsChannel.broadcast_replace_to(
        game,
        target: "square_#{game.share_hash}_#{sq}",
        html: ApplicationController.render(
          partial: "games/square",
          locals: { game: game, sq: sq, piece: piece, position: position, animate: animate, viewer_side: "white", file: nil, rank: nil }
        )
      )
    end

    def broadcast_entire_board(game, position, move_uci)
      Turbo::StreamsChannel.broadcast_replace_to(
        game,
        target: ActionView::RecordIdentifier.dom_id(game, :board),
        html: ApplicationController.render(
          partial: "games/board",
          locals: { game: game, position: position, viewer_side: "white", last_move_uci: move_uci, coordinates_enabled: false }
        )
      )
    end

    def broadcast_moves_list(game)
      Turbo::StreamsChannel.broadcast_replace_to(
        game,
        target: ActionView::RecordIdentifier.dom_id(game, :moves),
        html: ApplicationController.render(
          partial: "games/moves",
          locals: { game: game }
        )
      )
    end
  end
end
