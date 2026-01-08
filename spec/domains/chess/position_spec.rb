require "spec_helper"
require_relative "../../../app/domains/chess/error"
require_relative "../../../app/domains/chess/fen"
require_relative "../../../app/domains/chess/move"
require_relative "../../../app/domains/chess/position"
require_relative "../../../app/domains/chess/rules/generate_pseudo_moves"
require_relative "../../../app/domains/chess/rules/castling"
require_relative "../../../app/domains/chess/rules/en_passant"
require_relative "../../../app/domains/chess/rules/validation"
require_relative "../../../app/domains/chess/rules/apply_move"
require_relative "../../../app/domains/chess/rules/check"
require_relative "../../../app/domains/chess/rules/legal_moves"
require_relative "../../../app/domains/chess/rules/endgame"
require_relative "../../../app/domains/chess/rules"

RSpec.describe Chess::Position do
  describe ".from_fen" do
    it "exposes piece placement and metadata" do
      fen = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
      position = described_class.from_fen(fen)

      expect(position.side_to_move).to eq(:white)
      expect(position.castling_rights).to eq("KQkq")
      expect(position.en_passant_target).to be_nil
      expect(position.clocks).to eq({ halfmove: 0, fullmove: 1 })

      expect(position.piece_at("e1").fen).to eq("K")
      expect(position.piece_at("e8").fen).to eq("k")
      expect(position.piece_at("a2").fen).to eq("P")
      expect(position.piece_at("a3")).to be_nil
    end
  end

  describe "#find_king" do
    it "finds white king in starting position" do
      fen = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
      position = described_class.from_fen(fen)

      expect(position.find_king(:white)).to eq("e1")
    end

    it "finds black king in starting position" do
      fen = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
      position = described_class.from_fen(fen)

      expect(position.find_king(:black)).to eq("e8")
    end

    it "finds king after it has moved" do
      fen = "rnbq1bnr/ppppkppp/8/4p3/4P3/8/PPPPKPPP/RNBQ1BNR w - - 2 3"
      position = described_class.from_fen(fen)

      expect(position.find_king(:white)).to eq("e2")
      expect(position.find_king(:black)).to eq("e7")
    end

    it "returns nil when king is not found" do
      fen = "8/8/8/8/8/8/8/8 w - - 0 1"
      position = described_class.from_fen(fen)

      expect(position.find_king(:white)).to be_nil
      expect(position.find_king(:black)).to be_nil
    end
  end

  describe "#game_status" do
    it "returns 'active' for starting position" do
      fen = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
      position = described_class.from_fen(fen)

      expect(position.game_status).to eq("active")
    end

    it "returns 'check' when king is in check" do
      # White king in check from black rook
      fen = "4k3/8/8/8/8/8/4r3/4K3 w - - 0 1"
      position = described_class.from_fen(fen)

      expect(position.game_status).to eq("check")
    end

    it "returns 'checkmate' when king is in checkmate" do
      # Fool's mate: f3 e5, g4 Qh4#
      fen = "rnb1kbnr/pppp1ppp/8/4p3/6Pq/5P2/PPPPP2P/RNBQKBNR w KQkq - 1 3"
      position = described_class.from_fen(fen)

      expect(position.game_status).to eq("checkmate")
    end

    it "returns 'stalemate' when position is stalemate" do
      # White king on a1, black king on a3, black queen on b3 (stalemate for white)
      fen = "8/8/8/8/8/kq6/8/K7 w - - 0 1"
      position = described_class.from_fen(fen)

      expect(position.game_status).to eq("stalemate")
    end
  end
end
