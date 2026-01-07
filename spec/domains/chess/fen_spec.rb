require "spec_helper"
require_relative "../../../app/domains/chess/error"
require_relative "../../../app/domains/chess/fen"

RSpec.describe Chess::FEN do
  describe ".parse" do
    it "round-trips the canonical start position" do
      fen = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
      expect(described_class.parse(fen).to_s).to eq(fen)
    end

    it "round-trips a midgame position (with en-passant)" do
      fen = "rnbqkbnr/pppp1ppp/8/4p3/3P4/8/PPP1PPPP/RNBQKBNR b KQkq d3 0 2"
      expect(described_class.parse(fen).to_fen).to eq(fen)
    end

    it "round-trips a midgame position (no castling rights)" do
      fen = "8/8/8/2k5/8/8/5K2/8 w - - 37 78"
      expect(described_class.parse(fen).to_s).to eq(fen)
    end

    it "raises a domain error for invalid FEN" do
      fen = "8/8/8/8/8/8/8/8 w - - 0" # missing fullmove
      expect { described_class.parse(fen) }.to raise_error(Chess::FEN::ParseError)
    end

    it "rejects invalid en-passant squares" do
      fen = "8/8/8/8/8/8/8/8 w - e4 0 1"
      expect { described_class.parse(fen) }.to raise_error(Chess::FEN::ParseError)
    end
  end
end
