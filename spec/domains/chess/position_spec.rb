require "spec_helper"
require_relative "../../../app/domains/chess/error"
require_relative "../../../app/domains/chess/fen"
require_relative "../../../app/domains/chess/position"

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
end
