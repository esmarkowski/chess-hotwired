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
  validates :share_hash, uniqueness: true, allow_nil: true
  validates :mode, inclusion: { in: %w[solo multiplayer] }

  before_validation :set_default_fen
  before_validation :set_mode
  before_validation :generate_share_hash, on: :create

  # Use share_hash in URLs instead of ID
  def to_param
    share_hash
  end

  def in_play?
    active? || check?
  end

  def over?
    checkmate? || stalemate? || resigned?
  end

  def solo?
    mode == "solo"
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

  def set_mode
    # Auto-detect mode based on white_user and black_user
    if mode.blank? && white_user_id.present?
      self.mode = (white_user_id == black_user_id) ? "solo" : "multiplayer"
    end
  end

  def generate_share_hash
    loop do
      self.share_hash = SecureRandom.urlsafe_base64(8)
      break unless Game.exists?(share_hash: share_hash)
    end
  end
end
