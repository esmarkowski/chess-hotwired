class MoveRecord < ApplicationRecord
  belongs_to :game
  belongs_to :user

  after_create_commit :broadcast_game_update

  validates :ply, presence: true
  validates :uci, presence: true
  validates :fen_after, presence: true
  validates :castling_side, inclusion: { in: %w[kingside queenside], allow_nil: true }

  # Chess notation display methods
  def notation_suffix
    return "#" if is_checkmate
    return "+" if is_check
    ""
  end

  def special_move_notation
    return "O-O" if castling_side == "kingside"
    return "O-O-O" if castling_side == "queenside"
    return "e.p." if is_en_passant
    nil
  end

  def display_notation
    special = special_move_notation
    return "#{special}#{notation_suffix}" if special
    "#{uci}#{notation_suffix}"
  end

  private

  def broadcast_game_update
    # Get the previous move's UCI for clearing animation
    previous_move = game.move_records.where.not(id: id).order(:ply).last
    previous_uci = previous_move&.uci

    Games::BroadcastGameUpdateJob.perform_later(game_id, uci, previous_uci)
  end
end
