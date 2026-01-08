class Game < ApplicationRecord
  START_FEN = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1".freeze

  belongs_to :white_user, class_name: "User"
  belongs_to :black_user, class_name: "User", optional: true
  belongs_to :resigned_by_user, class_name: "User", optional: true

  has_many :move_records, dependent: :destroy

  enum :status, {
    active: "active",
    check: "check",
    checkmate: "checkmate",
    stalemate: "stalemate",
    resigned: "resigned"
  }, default: :active

  validates :fen, presence: true
  validates :status, presence: true

  before_validation :set_default_fen

  def in_play?
    active? || check?
  end

  def over?
    checkmate? || stalemate? || resigned?
  end

  def solo?
    white_user_id.present? && white_user_id == black_user_id
  end

  # Resign the game on behalf of the given user
  # Sets status to resigned and tracks who resigned
  # Determines result based on which side resigned
  def resign(user)
    raise ArgumentError, "User must be a player" unless side_for(user)

    transaction do
      side = side_for(user)
      result_value = side == :white ? "0-1" : "1-0"

      update!(
        status: :resigned,
        resigned_by_user_id: user.id,
        result: result_value
      )
    end
  end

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
