class User < ApplicationRecord
  has_secure_password

  has_many :white_games, class_name: "Game", foreign_key: "white_user_id", dependent: :destroy
  has_many :black_games, class_name: "Game", foreign_key: "black_user_id", dependent: :destroy

  before_validation :normalize_email

  validates :email, presence: true, uniqueness: { case_sensitive: false }

  private

  def normalize_email
    self.email = email.to_s.strip.downcase.presence
  end
end
