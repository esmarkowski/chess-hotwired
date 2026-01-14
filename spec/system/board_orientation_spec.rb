require "rails_helper"

RSpec.describe "Board Orientation", type: :system do
  let(:white_user) { User.create!(email: "white@example.com", password: "password") }
  let(:black_user) { User.create!(email: "black@example.com", password: "password") }
  let(:game) { Game.create!(white_user: white_user, black_user: black_user) }

  context "when playing as white" do
    before do
      sign_in_as(white_user)
      visit game_path(game)
    end

    it "shows light square (h1) on bottom right" do
      # Bottom right square for white should be h1 (light square)
      bottom_rank = page.all(".board__rank").last
      bottom_right_square = bottom_rank.all(".square").last
      expect(bottom_right_square["data-square"]).to eq("h1")
      expect(bottom_right_square[:class]).to include("square--light")
    end

    it "shows dark square (a1) on bottom left" do
      # Bottom left should be a1 (dark square)
      bottom_rank = page.all(".board__rank").last
      bottom_left_square = bottom_rank.all(".square").first
      expect(bottom_left_square["data-square"]).to eq("a1")
      expect(bottom_left_square[:class]).to include("square--dark")
    end

    it "shows files from left to right as a-h" do
      first_rank = page.all(".board__rank").first
      squares = first_rank.all(".square")
      files = squares.map { |sq| sq["data-file"] }
      expect(files).to eq(%w[a b c d e f g h])
    end
  end

  context "when playing as black" do
    before do
      sign_in_as(black_user)
      visit game_path(game)
    end

    it "shows light square (a8) on bottom right from black's perspective" do
      # For black, bottom-right should be a8 (light square)
      # The last rank element's last square should be a8
      bottom_rank = page.all(".board__rank").last
      bottom_right_square = bottom_rank.all(".square").last
      expect(bottom_right_square["data-square"]).to eq("a8")
      expect(bottom_right_square[:class]).to include("square--light")
    end

    it "shows dark square (h8) on bottom left from black's perspective" do
      # For black, bottom-left should be h8 (dark square)
      bottom_rank = page.all(".board__rank").last
      bottom_left_square = bottom_rank.all(".square").first
      expect(bottom_left_square["data-square"]).to eq("h8")
      expect(bottom_left_square[:class]).to include("square--dark")
    end

    it "shows h1 in top left from black's perspective" do
      # Top left from black's view should show h1 (light square)
      top_rank = page.all(".board__rank").first
      top_left_square = top_rank.all(".square").first
      expect(top_left_square["data-square"]).to eq("h1")
      expect(top_left_square[:class]).to include("square--light")
    end

    it "shows a1 in top right from black's perspective" do
      # Top right from black's view should show a1 (dark square)
      top_rank = page.all(".board__rank").first
      top_right_square = top_rank.all(".square").last
      expect(top_right_square["data-square"]).to eq("a1")
      expect(top_right_square[:class]).to include("square--dark")
    end
  end

  def sign_in_as(user)
    visit sign_in_path
    fill_in "Email", with: user.email
    fill_in "Password", with: "password"
    click_button "Sign in"
  end
end
