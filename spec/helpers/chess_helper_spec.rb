require "rails_helper"

RSpec.describe ChessHelper, type: :helper do
  describe "#captured_piece_stack" do
    it "returns empty string for blank fen" do
      expect(helper.captured_piece_stack("")).to eq("")
      expect(helper.captured_piece_stack(nil)).to eq("")
    end

    it "returns empty string for invalid piece" do
      expect(helper.captured_piece_stack("X")).to eq("")
    end

    it "renders Font Awesome stack for white pawn" do
      result = helper.captured_piece_stack("P")
      expect(result).to include("fa-stack")
      expect(result).to include("fa-chess-pawn")
      expect(result).to include("fa-ban")
      expect(result).to include("Tomato")
      expect(result).to include("piece--white")
    end

    it "renders Font Awesome stack for black pawn" do
      result = helper.captured_piece_stack("p")
      expect(result).to include("fa-stack")
      expect(result).to include("fa-chess-pawn")
      expect(result).to include("fa-ban")
      expect(result).to include("Tomato")
      expect(result).to include("piece--black")
    end

    it "renders Font Awesome stack for white queen" do
      result = helper.captured_piece_stack("Q")
      expect(result).to include("fa-chess-queen")
      expect(result).to include("piece--white")
    end

    it "renders Font Awesome stack for black knight" do
      result = helper.captured_piece_stack("n")
      expect(result).to include("fa-chess-knight")
      expect(result).to include("piece--black")
    end

    it "includes proper styling for white pieces" do
      result = helper.captured_piece_stack("R")
      expect(result).to include("--fa-primary-color: #000000")
      expect(result).to include("--fa-secondary-color: #f8f8f8")
    end

    it "includes proper styling for black pieces" do
      result = helper.captured_piece_stack("r")
      expect(result).to include("--fa-primary-color: #666")
      expect(result).to include("--fa-secondary-color: #000")
    end
  end
end
