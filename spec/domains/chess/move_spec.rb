require "spec_helper"
require_relative "../../../app/domains/chess/move"

RSpec.describe Chess::Move do
  describe "#to_uci" do
    it "converts basic move to UCI notation" do
      move = described_class.new(from: "e2", to: "e4")

      expect(move.to_uci).to eq("e2e4")
    end

    it "converts move with promotion to UCI notation" do
      move = described_class.new(from: "e7", to: "e8", promotion: "q")

      expect(move.to_uci).to eq("e7e8q")
    end

    it "handles nil promotion" do
      move = described_class.new(from: "e2", to: "e4", promotion: nil)

      expect(move.to_uci).to eq("e2e4")
    end

    it "handles empty string promotion" do
      move = described_class.new(from: "e2", to: "e4", promotion: "")

      expect(move.to_uci).to eq("e2e4")
    end
  end

  describe "#==" do
    it "compares moves for equality" do
      move1 = described_class.new(from: "e2", to: "e4")
      move2 = described_class.new(from: "e2", to: "e4")
      move3 = described_class.new(from: "e2", to: "e3")

      expect(move1).to eq(move2)
      expect(move1).not_to eq(move3)
    end

    it "considers promotion in equality" do
      move1 = described_class.new(from: "e7", to: "e8", promotion: "q")
      move2 = described_class.new(from: "e7", to: "e8", promotion: "q")
      move3 = described_class.new(from: "e7", to: "e8", promotion: "r")

      expect(move1).to eq(move2)
      expect(move1).not_to eq(move3)
    end
  end
end
