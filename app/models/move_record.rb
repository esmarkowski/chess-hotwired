class MoveRecord < ApplicationRecord
  belongs_to :game
  belongs_to :user

  after_create_commit :broadcast_game_update

  validates :ply, presence: true
  validates :uci, presence: true
  validates :fen_after, presence: true

  private

  def broadcast_game_update
    # Get the previous move's UCI for clearing animation
    previous_move = game.move_records.where.not(id: id).order(:ply).last
    previous_uci = previous_move&.uci

    Games::BroadcastGameUpdateJob.perform_later(game_id, uci, previous_uci)
  end
end
