class MovesController < ApplicationController
  before_action :require_login!
  before_action :set_current_game

  def create
    result = Games::SubmitMove.call(
      game: current_game,
      user: current_user,
      from: params.dig(:move, :from),
      to: params.dig(:move, :to),
      promotion: params.dig(:move, :promotion)
    )

    respond_to do |format|
      format.turbo_stream { head :ok }
      format.html { redirect_to game_path(current_game) }
      format.json do
        position = Chess::Position.from_fen(result.game.fen)
        render json: { fen: result.game.fen, status: result.game.status, result: result.game.result }
      end
    end
  rescue Games::SubmitMove::NotPlayer
    respond_to do |format|
      format.turbo_stream { head :forbidden }
      format.json { render json: { error: "not a player" }, status: :forbidden }
      format.html { redirect_to game_path(current_game), alert: "You are not a player in this game" }
    end
  rescue Games::SubmitMove::NotYourTurn
    respond_to do |format|
      format.turbo_stream { head :unprocessable_content }
      format.json { render json: { error: "not your turn" }, status: :unprocessable_content }
      format.html { redirect_to game_path(current_game), alert: "It's not your turn" }
    end
  rescue Games::SubmitMove::IllegalMove
    respond_to do |format|
      format.turbo_stream { head :unprocessable_content }
      format.json { render json: { error: "illegal move" }, status: :unprocessable_content }
      format.html { redirect_to game_path(current_game), alert: "Illegal move" }
    end
  end

  private

  def set_current_game
    Current.game = Game.find_by!(share_hash: params[:game_share_hash])
  end
end
