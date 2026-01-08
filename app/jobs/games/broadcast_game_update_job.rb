module Games
  class BroadcastGameUpdateJob < ApplicationJob
    queue_as :default

    def perform(game_id)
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

      Turbo::StreamsChannel.broadcast_replace_to(
        game,
        target: ActionView::RecordIdentifier.dom_id(game, :board),
        html: ApplicationController.render(
          partial: "games/board",
          locals: { game: game, position: position, viewer_side: "white" }
        )
      )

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
