require "rails_helper"

RSpec.describe "Board 180° Rotation", type: :system do
  let(:white_user) { User.create!(email: "white@example.com", password: "password") }
  let(:black_user) { User.create!(email: "black@example.com", password: "password") }
  let(:game) { Game.create!(white_user: white_user, black_user: black_user) }

  def sign_in_as(user)
    visit sign_in_path
    fill_in "Email", with: user.email
    fill_in "Password", with: "password"
    click_button "Sign in"
  end

  def get_board_layout
    # Get all squares in visual order (top-to-bottom, left-to-right)
    ranks = page.all(".board__rank")
    layout = []
    ranks.each do |rank_el|
      row = rank_el.all(".square").map do |sq|
        {
          square: sq["data-square"],
          color: sq[:class].include?("square--light") ? "light" : "dark"
        }
      end
      layout << row
    end
    layout
  end

  context "chess board color rules" do
    it "verifies a1 is dark and h1 is light" do
      # In chess, a1 is always a dark square, h1 is always light
      # This is the fundamental rule that determines all other colors
      sign_in_as(white_user)
      visit game_path(game)
      
      a1_square = page.find("[data-square='a1']")
      h1_square = page.find("[data-square='h1']")
      
      expect(a1_square[:class]).to include("square--dark"), "a1 must be dark"
      expect(h1_square[:class]).to include("square--light"), "h1 must be light"
    end

    it "verifies a8 is light and h8 is dark" do
      sign_in_as(white_user)
      visit game_path(game)
      
      a8_square = page.find("[data-square='a8']")
      h8_square = page.find("[data-square='h8']")
      
      expect(a8_square[:class]).to include("square--light"), "a8 must be light"
      expect(h8_square[:class]).to include("square--dark"), "h8 must be dark"
    end
  end

  context "white's perspective (standard orientation)" do
    before do
      sign_in_as(white_user)
      visit game_path(game)
    end

    it "has rank 8 at the top" do
      top_rank = page.all(".board__rank").first
      top_left = top_rank.all(".square").first
      expect(top_left["data-square"]).to eq("a8")
    end

    it "has rank 1 at the bottom" do
      bottom_rank = page.all(".board__rank").last
      bottom_left = bottom_rank.all(".square").first
      expect(bottom_left["data-square"]).to eq("a1")
    end

    it "has files a-h from left to right in all ranks" do
      page.all(".board__rank").each do |rank_el|
        files = rank_el.all(".square").map { |sq| sq["data-file"] }
        expect(files).to eq(%w[a b c d e f g h])
      end
    end

    it "has light square in bottom-right corner (h1)" do
      bottom_rank = page.all(".board__rank").last
      bottom_right = bottom_rank.all(".square").last
      expect(bottom_right["data-square"]).to eq("h1")
      expect(bottom_right[:class]).to include("square--light")
    end
  end

  context "black's perspective (180° rotation)" do
    before do
      sign_in_as(black_user)
      visit game_path(game)
    end

    it "has rank 1 at the top (rotated from white's bottom)" do
      top_rank = page.all(".board__rank").first
      top_left = top_rank.all(".square").first
      # After 180° rotation, what was white's bottom-right (h1) is now top-left
      expect(top_left["data-square"]).to eq("h1")
    end

    it "has rank 8 at the bottom (rotated from white's top)" do
      bottom_rank = page.all(".board__rank").last
      bottom_left = bottom_rank.all(".square").first
      # After 180° rotation, what was white's top-right (h8) is now bottom-left
      expect(bottom_left["data-square"]).to eq("h8")
    end

    it "has files h-a from left to right in all ranks (reversed)" do
      page.all(".board__rank").each do |rank_el|
        files = rank_el.all(".square").map { |sq| sq["data-file"] }
        expect(files).to eq(%w[h g f e d c b a])
      end
    end

    it "has light square in bottom-right corner (a8)" do
      # After 180° rotation, what was white's top-left (a8) is now bottom-right
      bottom_rank = page.all(".board__rank").last
      bottom_right = bottom_rank.all(".square").last
      expect(bottom_right["data-square"]).to eq("a8")
      expect(bottom_right[:class]).to include("square--light")
    end

    it "maintains correct square colors after rotation" do
      # The square colors should remain the same regardless of orientation
      # a1 is always dark, h1 is always light, etc.
      layout = get_board_layout
      
      # Check all four corners
      top_left = layout.first.first
      top_right = layout.first.last
      bottom_left = layout.last.first
      bottom_right = layout.last.last
      
      expect(top_left[:square]).to eq("h1")
      expect(top_left[:color]).to eq("light"), "h1 must remain light"
      
      expect(top_right[:square]).to eq("a1")
      expect(top_right[:color]).to eq("dark"), "a1 must remain dark"
      
      expect(bottom_left[:square]).to eq("h8")
      expect(bottom_left[:color]).to eq("dark"), "h8 must remain dark"
      
      expect(bottom_right[:square]).to eq("a8")
      expect(bottom_right[:color]).to eq("light"), "a8 must remain light"
    end
  end

  context "180° rotation verification" do
    it "ensures every square's position is correctly rotated" do
      # White's perspective
      sign_in_as(white_user)
      visit game_path(game)
      white_layout = get_board_layout
      
      # Black's perspective
      sign_in_as(black_user)
      visit game_path(game)
      black_layout = get_board_layout
      
      # For each position in white's view, verify it appears at the rotated position in black's view
      white_layout.each_with_index do |row, row_idx|
        row.each_with_index do |square, col_idx|
          # 180° rotation: (x, y) -> (7-x, 7-y)
          rotated_row_idx = 7 - row_idx
          rotated_col_idx = 7 - col_idx
          
          rotated_square = black_layout[rotated_row_idx][rotated_col_idx]
          
          expect(square[:square]).to eq(rotated_square[:square]),
            "Square at position (#{row_idx},#{col_idx}) should be at (#{rotated_row_idx},#{rotated_col_idx}) after rotation"
          
          expect(square[:color]).to eq(rotated_square[:color]),
            "Square #{square[:square]} color should remain #{square[:color]} after rotation"
        end
      end
    end
  end
end
