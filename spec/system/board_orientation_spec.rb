require "rails_helper"

RSpec.describe "Board Orientation", type: :system do
  let(:white_user) { User.create!(email: "white_orient@example.com", password: "password") }
  let(:black_user) { User.create!(email: "black_orient@example.com", password: "password") }
  let(:game) { Game.create!(white_user: white_user, black_user: black_user) }

  # Chess square colors (immutable facts):
  # a1 = DARK, h1 = LIGHT
  # a8 = LIGHT, h8 = DARK

  context "when playing as white" do
    before do
      sign_in_as(white_user)
      visit game_path(game)
      sleep 0.5
    end

    it "has h1 (LIGHT) in bottom-right visual corner" do
      ranks = page.all(".board__rank")
      expect(ranks.length).to eq(8)
      bottom_right = ranks.last.all(".square").last
      
      expect(bottom_right["data-square"]).to eq("h1")
      expect(bottom_right[:class]).to include("square--light"), 
        "h1 must be LIGHT (visual bottom-right for white)"
    end

    it "has a1 (DARK) in bottom-left visual corner" do
      ranks = page.all(".board__rank")
      bottom_left = ranks.last.all(".square").first
      
      expect(bottom_left["data-square"]).to eq("a1")
      expect(bottom_left[:class]).to include("square--dark"),
        "a1 must be DARK (visual bottom-left for white)"
    end

    it "has a8 (LIGHT) in top-left visual corner" do
      ranks = page.all(".board__rank")
      top_left = ranks.first.all(".square").first
      
      expect(top_left["data-square"]).to eq("a8")
      expect(top_left[:class]).to include("square--light"),
        "a8 must be LIGHT (visual top-left for white)"
    end

    it "has h8 (DARK) in top-right visual corner" do
      ranks = page.all(".board__rank")
      top_right = ranks.first.all(".square").last
      
      expect(top_right["data-square"]).to eq("h8")
      expect(top_right[:class]).to include("square--dark"),
        "h8 must be DARK (visual top-right for white)"
    end
  end

  context "when playing as black" do
    before do
      sign_in_as(black_user)
      visit game_path(game)
      sleep 0.5
    end

    it "renders rank 8 in the LAST (bottom) row visually" do
      ranks = page.all(".board__rank")
      # The LAST rendered rank element should contain rank 8 squares
      last_rank_squares = ranks.last.all(".square")
      ranks_in_last_row = last_rank_squares.map { |sq| sq["data-rank"] }.uniq
      expect(ranks_in_last_row).to eq(["8"]), 
        "Last (bottom) visual row must be rank 8 for black"
    end

    it "renders rank 1 in the FIRST (top) row visually" do
      ranks = page.all(".board__rank")
      # The FIRST rendered rank element should contain rank 1 squares
      first_rank_squares = ranks.first.all(".square")
      ranks_in_first_row = first_rank_squares.map { |sq| sq["data-rank"] }.uniq
      expect(ranks_in_first_row).to eq(["1"]),
        "First (top) visual row must be rank 1 for black"
    end

    it "has a8 (LIGHT) in bottom-right visual corner" do
      ranks = page.all(".board__rank")
      expect(ranks.length).to eq(8)
      bottom_right = ranks.last.all(".square").last
      
      expect(bottom_right["data-square"]).to eq("a8")
      expect(bottom_right[:class]).to include("square--light"),
        "a8 must be LIGHT (visual bottom-right for black)"
    end

    it "has h8 (DARK) in bottom-left visual corner" do
      ranks = page.all(".board__rank")
      bottom_left = ranks.last.all(".square").first
      
      expect(bottom_left["data-square"]).to eq("h8")
      expect(bottom_left[:class]).to include("square--dark"),
        "h8 must be DARK (visual bottom-left for black)"
    end

    it "has h1 (LIGHT) in top-left visual corner" do
      ranks = page.all(".board__rank")
      top_left = ranks.first.all(".square").first
      
      expect(top_left["data-square"]).to eq("h1")
      expect(top_left[:class]).to include("square--light"),
        "h1 must be LIGHT (visual top-left for black)"
    end

    it "has a1 (DARK) in top-right visual corner" do
      ranks = page.all(".board__rank")
      top_right = ranks.first.all(".square").last
      
      expect(top_right["data-square"]).to eq("a1")
      expect(top_right[:class]).to include("square--dark"),
        "a1 must be DARK (visual top-right for black)"
    end
  end
end
