class MovesController < ApplicationController
  before_action :require_login!

  def create
    game = Game.find(params[:game_id])
    result = Games::SubmitMove.call(
      game: game,
      user: current_user,
      from: params.dig(:move, :from),
      to: params.dig(:move, :to),
      promotion: params.dig(:move, :promotion)
    )

    position = Chess::Position.from_fen(result.game.fen)

    # Broadcast to other players/spectators after responding
    Games::BroadcastGameUpdateJob.perform_later(game.id)

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.replace(
            ActionView::RecordIdentifier.dom_id(game, :board),
            partial: "games/board",
            locals: { game: game, position: position, viewer_side: game.side_for(current_user)&.to_s || "white" }
          ),
          turbo_stream.replace(
            ActionView::RecordIdentifier.dom_id(game, :turn),
            partial: "games/turn_indicator",
            locals: { game: game, position: position }
          ),
          turbo_stream.replace(
            ActionView::RecordIdentifier.dom_id(game, :moves),
            partial: "games/moves",
            locals: { game: game }
          )
        ]
      end
      format.html { redirect_to game_path(game) }
      format.json { render json: { fen: result.game.fen, status: result.game.status, result: result.game.result } }
    end
  rescue Games::SubmitMove::NotPlayer
    render json: { error: "not a player" }, status: :forbidden
  rescue Games::SubmitMove::NotYourTurn
    render json: { error: "not your turn" }, status: :unprocessable_content
  rescue Games::SubmitMove::IllegalMove
    render json: { error: "illegal move" }, status: :unprocessable_content
  end

  private
end
