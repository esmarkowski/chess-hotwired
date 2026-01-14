require "rails_helper"

RSpec.describe "Board Visual Corners", type: :system do
  let(:white_user) { User.create!(email: "white@example.com", password: "password") }
  let(:black_user) { User.create!(email: "black@example.com", password: "password") }
  let(:game) { Game.create!(white_user: white_user, black_user: black_user) }

  context "white's perspective" do
    before do
      sign_in_as(white_user)
      visit game_path(game)
    end

    it "has correct squares and colors in all four visual corners" do
      ranks = page.all(".board__rank")
      
      # Top-left visual corner (first rank, first square)
      top_left = ranks.first.all(".square").first
      expect(top_left["data-square"]).to eq("a8")
      expect(top_left[:class]).to include("square--light"), "a8 must be light"
      
      # Top-right visual corner (first rank, last square)
      top_right = ranks.first.all(".square").last
      expect(top_right["data-square"]).to eq("h8")
      expect(top_right[:class]).to include("square--dark"), "h8 must be dark"
      
      # Bottom-left visual corner (last rank, first square)
      bottom_left = ranks.last.all(".square").first
      expect(bottom_left["data-square"]).to eq("a1")
      expect(bottom_left[:class]).to include("square--dark"), "a1 must be dark"
      
      # Bottom-right visual corner (last rank, last square)
      bottom_right = ranks.last.all(".square").last
      expect(bottom_right["data-square"]).to eq("h1")
      expect(bottom_right[:class]).to include("square--light"), "h1 must be light"
    end
  end

  context "black's perspective" do
    before do
      sign_in_as(black_user)
      visit game_path(game)
    end

    it "has correct squares and colors in all four visual corners" do
      ranks = page.all(".board__rank")
      
      # Top-left visual corner (first rank, first square)
      top_left = ranks.first.all(".square").first
      expect(top_left["data-square"]).to eq("h1")
      expect(top_left[:class]).to include("square--light"), "h1 must be light (visual top-left)"
      
      # Top-right visual corner (first rank, last square)
      top_right = ranks.first.all(".square").last
      expect(top_right["data-square"]).to eq("a1")
      expect(top_right[:class]).to include("square--dark"), "a1 must be dark (visual top-right)"
      
      # Bottom-left visual corner (last rank, first square)
      bottom_left = ranks.last.all(".square").first
      expect(bottom_left["data-square"]).to eq("h8")
      expect(bottom_left[:class]).to include("square--dark"), "h8 must be dark (visual bottom-left)"
      
      # Bottom-right visual corner (last rank, last square)
      bottom_right = ranks.last.all(".square").last
      expect(bottom_right["data-square"]).to eq("a8")
      expect(bottom_right[:class]).to include("square--light"), "a8 must be light (visual bottom-right)"
    end

    it "has coordinate labels on visual bottom edge (rank 8)" do
      bottom_rank = page.all(".board__rank").last
      return if bottom_rank.nil?
      
      bottom_rank.all(".square").each do |square|
        expect(square["data-rank"]).to eq("8")
        expect(square[:class]).to include("square--bottom-edge")
      end
    end

    it "has coordinate labels on visual left edge (file h)" do
      page.all(".board__rank").each do |rank_el|
        left_square = rank_el.all(".square").first
        expect(left_square["data-file"]).to eq("h")
        expect(left_square[:class]).to include("square--left-edge")
      end
    end
  end
end
