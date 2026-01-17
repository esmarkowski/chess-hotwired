class ForkRequest < ApplicationRecord
  belongs_to :source_game, class_name: "Game"
  belongs_to :source_move_record, class_name: "MoveRecord"
  belongs_to :requester, class_name: "User"
  belongs_to :opponent, class_name: "User"
  belongs_to :forked_game, class_name: "Game", optional: true

  enum :status, {
    pending: "pending",
    accepted: "accepted",
    declined: "declined"
  }, default: :pending

  validates :status, presence: true
  validates :source_game, :source_move_record, :requester, :opponent, presence: true

  validates :source_move_record_id,
           uniqueness: {
             scope: %i[source_game_id requester_id opponent_id status],
             message: "fork request already exists"
           }

  validate :opponent_and_requester_must_differ

  def source_fen_after
    source_fen.presence || source_move_record.fen_after
  end

  private

  def opponent_and_requester_must_differ
    return if requester_id.blank? || opponent_id.blank?

    errors.add(:opponent_id, "must be different from requester") if opponent_id == requester_id
  end
end
