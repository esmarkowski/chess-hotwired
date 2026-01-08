require 'rails_helper'

RSpec.describe Game, type: :model do
  let(:white_user) { User.create!(email: "white@example.com", password: "password123") }
  let(:black_user) { User.create!(email: "black@example.com", password: "password123") }
  let(:game) { Game.create!(white_user: white_user, black_user: black_user) }

  describe "associations" do
    it "belongs to white_user" do
      expect(game.white_user).to eq(white_user)
    end

    it "belongs to black_user" do
      expect(game.black_user).to eq(black_user)
    end

    it "can have nil black_user" do
      solo_game = Game.create!(white_user: white_user)
      expect(solo_game.black_user).to be_nil
    end

    it "can have nil resigned_by_user" do
      expect(game.resigned_by_user).to be_nil
    end

    it "has many move_records" do
      expect(game.move_records).to eq([])
    end
  end

  describe "validations" do
    it "sets default fen when blank" do
      game = Game.create!(white_user: white_user, fen: nil)
      expect(game.fen).to eq(Game::START_FEN)
    end

    it "requires status" do
      game = Game.new(white_user: white_user, status: nil)
      expect(game.valid?).to be false
      expect(game.errors[:status]).to be_present
    end
  end

  describe "enum status" do
    it "defines status values" do
      expect(Game.statuses).to eq({
        "active" => "active",
        "check" => "check",
        "checkmate" => "checkmate",
        "stalemate" => "stalemate",
        "resigned" => "resigned"
      })
    end

    it "provides predicate methods" do
      game = Game.new(status: :active)
      expect(game.active?).to be true
      expect(game.check?).to be false

      game.status = :check
      expect(game.active?).to be false
      expect(game.check?).to be true

      game.status = :checkmate
      expect(game.checkmate?).to be true

      game.status = :stalemate
      expect(game.stalemate?).to be true

      game.status = :resigned
      expect(game.resigned?).to be true
    end
  end

  describe "#in_play?" do
    it "returns true for active games" do
      game.update!(status: :active)
      expect(game.in_play?).to be true
    end

    it "returns true for games in check" do
      game.update!(status: :check)
      expect(game.in_play?).to be true
    end

    it "returns false for checkmate" do
      game.update!(status: :checkmate)
      expect(game.in_play?).to be false
    end

    it "returns false for stalemate" do
      game.update!(status: :stalemate)
      expect(game.in_play?).to be false
    end

    it "returns false for resigned games" do
      game.update!(status: :resigned)
      expect(game.in_play?).to be false
    end
  end

  describe "#over?" do
    it "returns false for active games" do
      game.update!(status: :active)
      expect(game.over?).to be false
    end

    it "returns false for games in check" do
      game.update!(status: :check)
      expect(game.over?).to be false
    end

    it "returns true for checkmate" do
      game.update!(status: :checkmate)
      expect(game.over?).to be true
    end

    it "returns true for stalemate" do
      game.update!(status: :stalemate)
      expect(game.over?).to be true
    end

    it "returns true for resigned games" do
      game.update!(status: :resigned)
      expect(game.over?).to be true
    end
  end

  describe "#solo?" do
    it "returns false for games with different players" do
      expect(game.solo?).to be false
    end

    it "returns true when white and black are the same user" do
      solo_game = Game.create!(white_user: white_user, black_user: white_user, mode: "solo")
      expect(solo_game.solo?).to be true
    end

    it "returns false when black_user is nil" do
      solo_game = Game.create!(white_user: white_user)
      expect(solo_game.solo?).to be false
    end
  end

  describe "#resign" do
    context "when white player resigns" do
      it "sets status to resigned" do
        game.resign(white_user)
        expect(game.resigned?).to be true
      end

      it "tracks who resigned" do
        game.resign(white_user)
        expect(game.resigned_by_user_id).to eq(white_user.id)
      end

      it "sets result to 0-1 (black wins)" do
        game.resign(white_user)
        expect(game.result).to eq("0-1")
      end
    end

    context "when black player resigns" do
      it "sets status to resigned" do
        game.resign(black_user)
        expect(game.resigned?).to be true
      end

      it "tracks who resigned" do
        game.resign(black_user)
        expect(game.resigned_by_user_id).to eq(black_user.id)
      end

      it "sets result to 1-0 (white wins)" do
        game.resign(black_user)
        expect(game.result).to eq("1-0")
      end
    end

    context "when non-player tries to resign" do
      it "raises an error" do
        other_user = User.create!(email: "other@example.com", password: "password123")
        expect { game.resign(other_user) }.to raise_error(ArgumentError, "User must be a player")
      end
    end

    context "transactional behavior" do
      it "updates all attributes in a transaction" do
        game.resign(white_user)
        game.reload

        expect(game.status).to eq("resigned")
        expect(game.resigned_by_user_id).to eq(white_user.id)
        expect(game.result).to eq("0-1")
      end
    end
  end

  describe "#side_for" do
    it "returns :white for white player" do
      expect(game.side_for(white_user)).to eq(:white)
    end

    it "returns :black for black player" do
      expect(game.side_for(black_user)).to eq(:black)
    end

    it "returns nil for non-player" do
      other_user = User.create!(email: "other@example.com", password: "password123")
      expect(game.side_for(other_user)).to be_nil
    end

    it "returns nil for nil user" do
      expect(game.side_for(nil)).to be_nil
    end

    context "solo game (same user for both sides)" do
      let(:solo_game) { Game.create!(white_user: white_user, black_user: white_user, mode: "solo") }

      it "returns :white when checking white_user_id" do
        expect(solo_game.side_for(white_user)).to eq(:white)
      end
    end
  end

  describe "default values" do
    it "sets default FEN on creation" do
      new_game = Game.create!(white_user: white_user)
      expect(new_game.fen).to eq(Game::START_FEN)
    end

    it "sets default status to active" do
      new_game = Game.create!(white_user: white_user)
      expect(new_game.status).to eq("active")
    end

    it "does not override provided FEN" do
      custom_fen = "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1"
      new_game = Game.create!(white_user: white_user, fen: custom_fen)
      expect(new_game.fen).to eq(custom_fen)
    end
  end
end
