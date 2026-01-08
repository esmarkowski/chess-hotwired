class GamesController < ApplicationController
  before_action :require_login!

  def create
    game = Game.new(white_user: current_user)
    game.black_user = current_user if params[:mode].to_s == "solo"

    if game.save
      redirect_to game_path(game), notice: "Game created"
    else
      redirect_to root_path, alert: game.errors.full_messages.to_sentence
    end
  end

  def show
    @game = Game.find(params[:id])
    @position = Chess::Position.from_fen(@game.fen)

    @viewer_side = if @game.white_user_id == current_user.id && @game.black_user_id == current_user.id
      "white"
    else
      @game.side_for(current_user)&.to_s
    end
  end

  def join
    game = Game.find(params[:id])

    if game.black_user_id.present?
      redirect_to game_path(game), alert: "Game already has a black player"
      return
    end

    if game.white_user_id == current_user.id
      redirect_to game_path(game), alert: "You are already the white player"
      return
    end

    game.update!(black_user: current_user)
    redirect_to game_path(game), notice: "Joined as black"
  end

  def legal_moves
    game = Game.find(params[:id])
    position = Chess::Position.from_fen(game.fen)

    side = if game.white_user_id == current_user.id && game.black_user_id == current_user.id
      position.side_to_move
    else
      game.side_for(current_user)
    end

    unless side
      render json: { error: "not a player" }, status: :forbidden
      return
    end

    # Only allow moves if it's the player's turn
    if position.side_to_move != side
      render json: { from: params[:sq], moves: [] }
      return
    end

    sq = params[:sq].to_s
    moves = Chess::Rules.legal_moves(position, sq, side: side)
    render json: { from: sq, moves: moves.map { |m| { to: m.to.to_s, promotion: m.promotion.presence } } }
  end

  def export
    game = Game.find(params[:id])
    render json: { fen: game.fen }
  end
end
