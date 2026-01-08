class MoveRecord < ApplicationRecord
  belongs_to :game
  belongs_to :user

  validates :ply, presence: true
  validates :uci, presence: true
  validates :fen_after, presence: true
end
