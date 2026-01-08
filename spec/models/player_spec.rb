require 'rails_helper'

RSpec.describe Player do
  let(:white_user) { User.create!(email: "white@example.com", password: "password123") }
  let(:black_user) { User.create!(email: "black@example.com", password: "password123") }
  let(:game) { Game.create!(white_user: white_user, black_user: black_user) }

  describe "#initialize" do
    it "sets user and game" do
      player = Player.new(user: white_user, game: game)
      expect(player.user).to eq(white_user)
      expect(player.game).to eq(game)
    end
  end

  describe "#white?" do
    it "returns true when user is white player" do
      player = Player.new(user: white_user, game: game)
      expect(player.white?).to be true
    end

    it "returns false when user is black player" do
      player = Player.new(user: black_user, game: game)
      expect(player.white?).to be false
    end

    it "returns false when user is not a player" do
      other_user = User.create!(email: "other@example.com", password: "password123")
      player = Player.new(user: other_user, game: game)
      expect(player.white?).to be false
    end
  end

  describe "#black?" do
    it "returns true when user is black player" do
      player = Player.new(user: black_user, game: game)
      expect(player.black?).to be true
    end

    it "returns false when user is white player" do
      player = Player.new(user: white_user, game: game)
      expect(player.black?).to be false
    end

    it "returns false when user is not a player" do
      other_user = User.create!(email: "other@example.com", password: "password123")
      player = Player.new(user: other_user, game: game)
      expect(player.black?).to be false
    end
  end

  describe "#side" do
    it "returns :white for white player" do
      player = Player.new(user: white_user, game: game)
      expect(player.side).to eq(:white)
    end

    it "returns :black for black player" do
      player = Player.new(user: black_user, game: game)
      expect(player.side).to eq(:black)
    end

    it "returns nil for non-player" do
      other_user = User.create!(email: "other@example.com", password: "password123")
      player = Player.new(user: other_user, game: game)
      expect(player.side).to be_nil
    end

    context "solo game (same user for both sides)" do
      let(:solo_game) { Game.create!(white_user: white_user, black_user: white_user, mode: "solo") }

      it "returns the side to move (white at start)" do
        player = Player.new(user: white_user, game: solo_game)
        expect(player.side).to eq(:white)
      end

      it "returns the side to move (black after white moves)" do
        solo_game.update!(fen: "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1")
        player = Player.new(user: white_user, game: solo_game)
        expect(player.side).to eq(:black)
      end
    end
  end

  describe "#turn?" do
    context "white player" do
      let(:player) { Player.new(user: white_user, game: game) }

      it "returns true when it's white's turn (starting position)" do
        expect(player.turn?).to be true
      end

      it "returns false when it's black's turn" do
        # After e2e4, it's black's turn
        game.update!(fen: "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1")
        expect(player.turn?).to be false
      end
    end

    context "black player" do
      let(:player) { Player.new(user: black_user, game: game) }

      it "returns false when it's white's turn (starting position)" do
        expect(player.turn?).to be false
      end

      it "returns true when it's black's turn" do
        game.update!(fen: "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1")
        expect(player.turn?).to be true
      end
    end

    context "non-player" do
      let(:other_user) { User.create!(email: "other@example.com", password: "password123") }
      let(:player) { Player.new(user: other_user, game: game) }

      it "returns false" do
        expect(player.turn?).to be false
      end
    end

    context "solo game" do
      let(:solo_game) { Game.create!(white_user: white_user, black_user: white_user, mode: "solo") }
      let(:player) { Player.new(user: white_user, game: solo_game) }

      it "returns true regardless of whose turn it is" do
        # White's turn
        expect(player.turn?).to be true

        # Black's turn
        solo_game.update!(fen: "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1")
        expect(player.turn?).to be true
      end
    end
  end

  describe "#can_move?" do
    let(:player) { Player.new(user: white_user, game: game) }

    it "returns true when player has a side, it's their turn, and game is in play" do
      expect(player.can_move?).to be true
    end

    it "returns false when it's not player's turn" do
      game.update!(fen: "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1")
      expect(player.can_move?).to be false
    end

    it "returns false when game is over (checkmate)" do
      game.update!(status: :checkmate)
      expect(player.can_move?).to be false
    end

    it "returns false when game is over (resigned)" do
      game.update!(status: :resigned)
      expect(player.can_move?).to be false
    end

    it "returns false for non-player" do
      other_user = User.create!(email: "other@example.com", password: "password123")
      non_player = Player.new(user: other_user, game: game)
      expect(non_player.can_move?).to be false
    end

    it "returns true when game is in check and it's player's turn" do
      game.update!(status: :check)
      expect(player.can_move?).to be true
    end
  end

  describe "delegation to user" do
    let(:player) { Player.new(user: white_user, game: game) }

    it "delegates email to user" do
      expect(player.email).to eq(white_user.email)
    end

    it "delegates id to user" do
      expect(player.id).to eq(white_user.id)
    end

    it "responds to user methods" do
      expect(player).to respond_to(:email)
      expect(player).to respond_to(:id)
    end

    it "raises NoMethodError for undefined methods" do
      expect { player.undefined_method }.to raise_error(NoMethodError)
    end
  end
end
