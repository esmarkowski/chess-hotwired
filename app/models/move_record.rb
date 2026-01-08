class MoveRecord < ApplicationRecord
  belongs_to :game
  belongs_to :user

  after_create_commit :broadcast_game_update

  validates :ply, presence: true
  validates :uci, presence: true
  validates :fen_after, presence: true

  private

  def broadcast_game_update
    # Store last move UCI in game for animation
    game.update_column(:last_move_uci, uci) if game.respond_to?(:last_move_uci)
    Games::BroadcastGameUpdateJob.perform_later(game_id, uci)
  end
end
