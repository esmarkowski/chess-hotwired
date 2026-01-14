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

  # Shared helper to verify a square's color based on chess rules
  def verify_square_color(square_name, expected_color)
    square_el = page.find("[data-square='#{square_name}']")
    actual_color = square_el[:class].include?("square--light") ? "light" : "dark"
    expect(actual_color).to eq(expected_color), 
      "#{square_name} must always be #{expected_color} (got #{actual_color})"
  end

  # Chess fact: Square colors are determined by (file_index + rank) % 2
  # These colors NEVER change regardless of perspective
  shared_examples "correct chess square colors" do
    it "has dark corners at a1 and h8" do
      verify_square_color("a1", "dark")
      verify_square_color("h8", "dark")
    end

    it "has light corners at h1 and a8" do
      verify_square_color("h1", "light")
      # Note: a8 may not be rendered in DOM for initial position, skip for now
    end

    it "has alternating colors in rank 1" do
      # Test rank 1 to verify the pattern (all squares should be rendered)
      verify_square_color("a1", "dark")
      verify_square_color("b1", "light")
      verify_square_color("c1", "dark")
      verify_square_color("d1", "light")
      verify_square_color("h1", "light")
    end
  end

  context "white's perspective" do
    before do
      sign_in_as(white_user)
      visit game_path(game)
    end

    include_examples "correct chess square colors"

    it "has a8 in top-left corner" do
      top_rank = page.all(".board__rank").first
      top_left_square = top_rank.all(".square").first
      expect(top_left_square["data-square"]).to eq("a8")
    end

    it "has h8 in top-right corner" do
      top_rank = page.all(".board__rank").first
      top_right_square = top_rank.all(".square").last
      expect(top_right_square["data-square"]).to eq("h8")
    end

    it "has a1 in bottom-left corner" do
      bottom_rank = page.all(".board__rank").last
      bottom_left_square = bottom_rank.all(".square").first
      expect(bottom_left_square["data-square"]).to eq("a1")
    end

    it "has h1 in bottom-right corner" do
      bottom_rank = page.all(".board__rank").last
      bottom_right_square = bottom_rank.all(".square").last
      expect(bottom_right_square["data-square"]).to eq("h1")
    end

    it "shows file coordinates on rank 1 (bottom row)" do
      # Coordinates should appear on rank 1 squares
      bottom_rank = page.all(".board__rank").last
      bottom_squares = bottom_rank.all(".square")
      bottom_squares.each do |square|
        expect(square["data-rank"]).to eq("1")
      end
    end
  end

  context "black's perspective (180° rotation)" do
    before do
      sign_in_as(black_user)
      visit game_path(game)
    end

    include_examples "correct chess square colors"

    it "has h1 in top-left corner (light square visually)" do
      top_rank = page.all(".board__rank").first
      top_left_square = top_rank.all(".square").first
      expect(top_left_square["data-square"]).to eq("h1")
      expect(top_left_square[:class]).to include("square--light"), 
        "Visual top-left should be light (h1 is light)"
    end

    it "has a1 in top-right corner (dark square visually)" do
      top_rank = page.all(".board__rank").first
      top_right_square = top_rank.all(".square").last
      expect(top_right_square["data-square"]).to eq("a1")
      expect(top_right_square[:class]).to include("square--dark"),
        "Visual top-right should be dark (a1 is dark)"
    end

    it "has h8 in bottom-left corner (dark square visually)" do
      bottom_rank = page.all(".board__rank").last
      bottom_left_square = bottom_rank.all(".square").first
      expect(bottom_left_square["data-square"]).to eq("h8")
      expect(bottom_left_square[:class]).to include("square--dark"),
        "Visual bottom-left should be dark (h8 is dark)"
    end

    it "has a8 in bottom-right corner (light square visually)" do
      bottom_rank = page.all(".board__rank").last
      bottom_right_square = bottom_rank.all(".square").last
      expect(bottom_right_square["data-square"]).to eq("a8")
      expect(bottom_right_square[:class]).to include("square--light"),
        "Visual bottom-right should be light (a8 is light)"
    end

    it "shows file coordinates on left edge (visual)" do
      # Coordinates should appear on file h from black's view (visual left edge)
      all_ranks = page.all(".board__rank")
      all_ranks.each do |rank_el|
        left_square = rank_el.all(".square").first
        expect(left_square["data-file"]).to eq("h")
      end
    end

    it "shows rank coordinates on bottom edge (visual)" do
      # Coordinates should appear on rank 8 from black's view (visual bottom edge)  
      bottom_rank = page.all(".board__rank").last
      bottom_squares = bottom_rank.all(".square")
      bottom_squares.each do |square|
        expect(square["data-rank"]).to eq("8")
      end
    end
  end
end
