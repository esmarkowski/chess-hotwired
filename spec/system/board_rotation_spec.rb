require "rails_helper"

RSpec.describe "Board Visual Corners", type: :system do
  let(:white_user) { User.create!(email: "white@example.com", password: "password") }
  let(:black_user) { User.create!(email: "black@example.com", password: "password") }
  let(:game) { Game.create!(white_user: white_user, black_user: black_user) }

  context "white's perspective" do
    before do
      sign_in_as(white_user)
      visit game_path(game)
      sleep 0.5 # Wait for page to fully render
    end

    it "has correct squares and colors in all four visual corners" do
      ranks = page.all(".board__rank")
      expect(ranks.length).to eq(8), "Board should have 8 ranks"
      
      # Top-left visual corner
      top_left = ranks.first.all(".square").first
      expect(top_left["data-square"]).to eq("a8")
      expect(top_left[:class]).to include("square--light")
      
      # Top-right visual corner
      top_right = ranks.first.all(".square").last
      expect(top_right["data-square"]).to eq("h8")
      expect(top_right[:class]).to include("square--dark")
      
      # Bottom-left visual corner
      bottom_left = ranks.last.all(".square").first
      expect(bottom_left["data-square"]).to eq("a1")
      expect(bottom_left[:class]).to include("square--dark")
      
      # Bottom-right visual corner
      bottom_right = ranks.last.all(".square").last
      expect(bottom_right["data-square"]).to eq("h1")
      expect(bottom_right[:class]).to include("square--light")
    end
  end

  context "black's perspective" do
    before do
      sign_in_as(black_user)
      visit game_path(game)
      sleep 0.5 # Wait for page to fully render
    end

    it "has correct squares and colors in all four visual corners" do
      ranks = page.all(".board__rank")
      expect(ranks.length).to eq(8), "Board should have 8 ranks"
      
      # Top-left visual corner
      top_left = ranks.first.all(".square").first
      expect(top_left["data-square"]).to eq("h1")
      expect(top_left[:class]).to include("square--light")
      
      # Top-right visual corner
      top_right = ranks.first.all(".square").last
      expect(top_right["data-square"]).to eq("a1")
      expect(top_right[:class]).to include("square--dark")
      
      # Bottom-left visual corner
      bottom_left = ranks.last.all(".square").first
      expect(bottom_left["data-square"]).to eq("h8")
      expect(bottom_left[:class]).to include("square--dark")
      
      # Bottom-right visual corner
      bottom_right = ranks.last.all(".square").last
      expect(bottom_right["data-square"]).to eq("a8")
      expect(bottom_right[:class]).to include("square--light")
    end

    it "has coordinate labels on visual bottom edge (rank 8)" do
      bottom_rank = page.all(".board__rank").last
      expect(bottom_rank).not_to be_nil
      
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
