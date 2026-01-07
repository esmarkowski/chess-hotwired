class Game < ApplicationRecord
  START_FEN = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1".freeze

  belongs_to :white_user, class_name: "User"
  belongs_to :black_user, class_name: "User", optional: true

  has_many :move_records, dependent: :destroy

  validates :fen, presence: true
  validates :status, presence: true

  before_validation :set_default_fen

  def side_for(user)
    return :white if user && user.id == white_user_id
    return :black if user && user.id == black_user_id

    nil
  end

  private

  def set_default_fen
    self.fen = START_FEN if fen.blank?
  end
end
