module Games
  class BroadcastGameUpdateJob < ApplicationJob
    queue_as :default

    def perform(game_id, move_uci = nil)
      game = Game.find_by(id: game_id)
      return unless game

      position = Chess::Position.from_fen(game.fen)

      Turbo::StreamsChannel.broadcast_replace_to(
        game,
        target: ActionView::RecordIdentifier.dom_id(game, :turn),
        html: ApplicationController.render(
          partial: "games/turn_indicator",
          locals: { game: game, position: position }
        )
      )

      # Instead of replacing the entire board, update only the squares that changed
      if move_uci && move_uci.length >= 4
        from_sq = move_uci[0..1]
        to_sq = move_uci[2..3]

        # Update the "from" square (now empty)
        Turbo::StreamsChannel.broadcast_replace_to(
          game,
          target: "square_#{game.id}_#{from_sq}",
          html: ApplicationController.render(
            partial: "games/square",
            locals: { game: game, sq: from_sq, piece: nil, position: position, animate: false, viewer_side: "white" }
          )
        )

        # Update the "to" square (with the piece and animation)
        Turbo::StreamsChannel.broadcast_replace_to(
          game,
          target: "square_#{game.id}_#{to_sq}",
          html: ApplicationController.render(
            partial: "games/square",
            locals: { game: game, sq: to_sq, piece: position.piece_at(to_sq), position: position, animate: true, viewer_side: "white" }
          )
        )

        # If move resulted in check, update the king's square to show check indicator
        if game.status == "check"
          king_to_find = position.side_to_move == :white ? "K" : "k"
          ("a".."h").each do |file|
            (1..8).each do |rank|
              king_sq = "#{file}#{rank}"
              king_piece = position.piece_at(king_sq)
              if king_piece&.to_s == king_to_find
                Turbo::StreamsChannel.broadcast_replace_to(
                  game,
                  target: "square_#{game.id}_#{king_sq}",
                  html: ApplicationController.render(
                    partial: "games/square",
                    locals: { game: game, sq: king_sq, piece: king_piece, position: position, animate: false, viewer_side: "white" }
                  )
                )
                break
              end
            end
          end
        end
      else
        # Fallback: replace entire board if we don't have move info
        Turbo::StreamsChannel.broadcast_replace_to(
          game,
          target: ActionView::RecordIdentifier.dom_id(game, :board),
          html: ApplicationController.render(
            partial: "games/board",
            locals: { game: game, position: position, viewer_side: "white", last_move_uci: move_uci }
          )
        )
      end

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
