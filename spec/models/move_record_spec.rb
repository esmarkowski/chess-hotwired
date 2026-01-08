require "rails_helper"

RSpec.describe MoveRecord, type: :model do
  let(:user) { User.create!(email: "player@example.com", password: "password", password_confirmation: "password") }
  let(:game) { Game.create!(white_user: user) }

  describe "validations" do
    it "validates presence of required fields" do
      move = MoveRecord.new(game: game, user: user)
      expect(move).not_to be_valid
      expect(move.errors[:ply]).to include("can't be blank")
      expect(move.errors[:uci]).to include("can't be blank")
      expect(move.errors[:fen_after]).to include("can't be blank")
    end

    it "validates castling_side values" do
      move = MoveRecord.new(
        game: game,
        user: user,
        ply: 1,
        uci: "e1g1",
        fen_after: "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1",
        castling_side: "invalid"
      )
      expect(move).not_to be_valid
      expect(move.errors[:castling_side]).to include("is not included in the list")
    end

    it "allows valid castling_side values" do
      move = MoveRecord.new(
        game: game,
        user: user,
        ply: 1,
        uci: "e1g1",
        fen_after: "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1",
        castling_side: "kingside"
      )
      expect(move).to be_valid

      move.castling_side = "queenside"
      expect(move).to be_valid

      move.castling_side = nil
      expect(move).to be_valid
    end
  end

  describe "#notation_suffix" do
    it "returns # for checkmate" do
      move = MoveRecord.new(is_checkmate: true, is_check: true)
      expect(move.notation_suffix).to eq("#")
    end

    it "returns + for check (but not checkmate)" do
      move = MoveRecord.new(is_check: true, is_checkmate: false)
      expect(move.notation_suffix).to eq("+")
    end

    it "returns empty string for normal moves" do
      move = MoveRecord.new(is_check: false, is_checkmate: false)
      expect(move.notation_suffix).to eq("")
    end
  end

  describe "#special_move_notation" do
    it "returns O-O for kingside castling" do
      move = MoveRecord.new(castling_side: "kingside")
      expect(move.special_move_notation).to eq("O-O")
    end

    it "returns O-O-O for queenside castling" do
      move = MoveRecord.new(castling_side: "queenside")
      expect(move.special_move_notation).to eq("O-O-O")
    end

    it "returns e.p. for en passant" do
      move = MoveRecord.new(is_en_passant: true)
      expect(move.special_move_notation).to eq("e.p.")
    end

    it "returns nil for normal moves" do
      move = MoveRecord.new
      expect(move.special_move_notation).to be_nil
    end
  end

  describe "#display_notation" do
    it "displays kingside castling with check" do
      move = MoveRecord.new(castling_side: "kingside", is_check: true, uci: "e1g1")
      expect(move.display_notation).to eq("O-O+")
    end

    it "displays queenside castling with checkmate" do
      move = MoveRecord.new(castling_side: "queenside", is_checkmate: true, is_check: true, uci: "e1c1")
      expect(move.display_notation).to eq("O-O-O#")
    end

    it "displays en passant without suffix" do
      move = MoveRecord.new(is_en_passant: true, uci: "e5d6")
      expect(move.display_notation).to eq("e.p.")
    end

    it "displays en passant with check" do
      move = MoveRecord.new(is_en_passant: true, is_check: true, uci: "e5d6")
      expect(move.display_notation).to eq("e.p.+")
    end

    it "displays regular move with UCI notation" do
      move = MoveRecord.new(uci: "e2e4")
      expect(move.display_notation).to eq("e2e4")
    end

    it "displays regular move with check" do
      move = MoveRecord.new(uci: "d1f3", is_check: true)
      expect(move.display_notation).to eq("d1f3+")
    end

    it "displays regular move with checkmate" do
      move = MoveRecord.new(uci: "h5f7", is_checkmate: true, is_check: true)
      expect(move.display_notation).to eq("h5f7#")
    end
  end
end
