class GamesController < ApplicationController
  before_action :require_login!
  before_action :set_current_game, only: %i[show legal_moves export resign]

  def index
    active_relation = Game.where("white_user_id = ? OR black_user_id = ?", current_user.id, current_user.id)
                          .where(status: [ :active, :check ])
                          .order(updated_at: :desc)
    @pagy_active, @active_games = pagy(active_relation, items: 10)

    finished_relation = Game.where("white_user_id = ? OR black_user_id = ?", current_user.id, current_user.id)
                            .where(status: [ :checkmate, :stalemate, :resigned ])
                            .order(updated_at: :desc)
    @pagy_finished, @finished_games = pagy(finished_relation, items: 10, page_param: :finished_page)
  end

  def create
    game = Game.new(white_user: current_user)
    game.mode = params[:mode] if params[:mode].present?
    game.black_user = current_user if game.solo?

    if game.save
      redirect_to game_path(game), notice: "Game created", flash: { game_share_hash: game.share_hash }
    else
      redirect_to root_path, alert: game.errors.full_messages.to_sentence
    end
  end

  def show
    @position = Chess::Position.from_fen(current_game.fen)

    @viewer_side = if current_player&.white? && current_player&.black?
      "white"
    else
      current_player&.side&.to_s
    end

    fresh_when(
      etag: [ current_game, ui_preferences, @viewer_side ],
      last_modified: current_game.updated_at,
      public: false
    )
  end

  def join
    game = Game.find_by!(share_hash: params[:share_hash])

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
    position = Chess::Position.from_fen(current_game.fen)

    unless current_player&.side
      render json: { error: "not a player", from: params[:sq], moves: [] }, status: :forbidden
      return
    end

    sq = params[:sq].to_s
    piece = position.piece_at(sq)

    # Allow viewing legal moves for any piece, but mark if it's not your turn
    if piece
      piece_side = piece.color
      moves = Chess::Rules.legal_moves(position, sq, side: piece_side)
      can_move = current_player.turn? && piece_side == current_player.side

      render json: {
        from: sq,
        moves: moves.map { |m| { to: m.to.to_s, promotion: m.promotion.presence } },
        your_side: current_player.side.to_s,
        piece_side: piece_side.to_s,
        can_move: can_move
      }
    else
      render json: { from: sq, moves: [], your_side: current_player.side.to_s }
    end
  end

  def export
    render json: { fen: current_game.fen }
  end

  def resign
    unless current_player&.side
      redirect_to game_path(current_game), alert: "You are not a player in this game"
      return
    end

    if current_game.over?
      redirect_to game_path(current_game), alert: "Game is already over"
      return
    end

    current_game.resign(current_user)
    redirect_to game_path(current_game), notice: "You have resigned"
  end

  private

  def set_current_game
    Current.game = Game.find_by!(share_hash: params[:share_hash])
  end
end
