require "spec_helper"
require_relative "../../../../app/domains/chess/error"
require_relative "../../../../app/domains/chess/fen"
require_relative "../../../../app/domains/chess/position"
require_relative "../../../../app/domains/chess/move"
require_relative "../../../../app/domains/chess/rules/generate_pseudo_moves"
require_relative "../../../../app/domains/chess/rules/apply_move"
require_relative "../../../../app/domains/chess/rules/check"
require_relative "../../../../app/domains/chess/rules/castling"
require_relative "../../../../app/domains/chess/rules/en_passant"
require_relative "../../../../app/domains/chess/rules/legal_moves"
require_relative "../../../../app/domains/chess/rules/endgame"
require_relative "../../../../app/domains/chess/rules"

RSpec.describe Chess::Rules do
  describe ".legal_moves" do
    it "generates basic pawn advances from the starting position" do
      position = Chess::Position.from_fen("rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1")

      moves = described_class.legal_moves(position, "e2", side: :white)
      tos = moves.map(&:to)

      expect(tos).to include("e3", "e4")
    end

    it "filters out moves that expose the king" do
      position = Chess::Position.from_fen("4r3/8/8/8/8/8/4R3/4K3 w - - 0 1")

      moves = described_class.legal_moves(position, "e2", side: :white)
      tos = moves.map(&:to)

      expect(tos).to match_array(%w[e3 e4 e5 e6 e7 e8])
    end

    it "includes en-passant captures when available" do
      position = Chess::Position.from_fen("4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 1")

      moves = described_class.legal_moves(position, "e5", side: :white)

      expect(moves.map(&:to)).to include("d6")
    end

    it "rejects en-passant if it would expose the king" do
      position = Chess::Position.from_fen("4r3/8/8/3pP3/8/8/8/4K3 w - d6 0 1")

      moves = described_class.legal_moves(position, "e5", side: :white)

      expect(moves.map(&:to)).not_to include("d6")
    end

    it "includes castling moves when rights exist and squares are empty" do
      position = Chess::Position.from_fen("4k3/8/8/8/8/8/8/R3K2R w KQ - 0 1")

      moves = described_class.legal_moves(position, "e1", side: :white)

      expect(moves.map(&:to)).to include("g1", "c1")
    end

    it "rejects castling when in check" do
      position = Chess::Position.from_fen("4k3/8/8/8/8/8/4r3/R3K2R w KQ - 0 1")

      moves = described_class.legal_moves(position, "e1", side: :white)

      expect(moves.map(&:to)).not_to include("g1", "c1")
    end

    it "rejects castling through check" do
      position = Chess::Position.from_fen("k4r2/8/8/8/8/8/8/R3K2R w KQ - 0 1")

      moves = described_class.legal_moves(position, "e1", side: :white)

      expect(moves.map(&:to)).to include("c1")
      expect(moves.map(&:to)).not_to include("g1")
    end
  end

  describe ".apply_move" do
    it "applies en-passant by removing the captured pawn" do
      position = Chess::Position.from_fen("4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 1")
      move = Chess::Move.new(from: "e5", to: "d6")

      next_position = described_class.apply_move(position, move)

      expect(next_position.fen.to_s).to eq("4k3/8/3P4/8/8/8/8/4K3 b - - 0 1")
    end

    it "applies castling by moving the rook" do
      position = Chess::Position.from_fen("4k3/8/8/8/8/8/8/R3K2R w KQ - 0 1")
      move = Chess::Move.new(from: "e1", to: "g1")

      next_position = described_class.apply_move(position, move)

      expect(next_position.fen.to_s).to eq("4k3/8/8/8/8/8/8/R4RK1 b - - 1 1")
    end
  end

  describe ".in_check?" do
    it "detects rook check" do
      position = Chess::Position.from_fen("4r3/8/8/8/8/8/8/4K3 w - - 0 1")
      expect(described_class.in_check?(position, side: :white)).to be(true)
    end
  end

  describe ".checkmate?" do
    it "detects a simple checkmate" do
      position = Chess::Position.from_fen("k7/1Q6/2K5/8/8/8/8/8 b - - 0 1")
      expect(described_class.checkmate?(position, side: :black)).to be(true)
    end
  end

  describe ".stalemate?" do
    it "detects a simple stalemate" do
      position = Chess::Position.from_fen("k7/2Q5/2K5/8/8/8/8/8 b - - 0 1")
      expect(described_class.stalemate?(position, side: :black)).to be(true)
    end
  end
end
