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

    respond_to do |format|
      format.turbo_stream { redirect_to game_path(game) }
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
