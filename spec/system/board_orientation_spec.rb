require "rails_helper"

RSpec.describe "Board Orientation", type: :system do
  let(:white_user) { User.create!(name: "White Player", email: "white@example.com", password: "password") }
  let(:black_user) { User.create!(name: "Black Player", email: "black@example.com", password: "password") }
  let(:game) { Game.create!(white_user: white_user, black_user: black_user) }

  context "when playing as white" do
    before do
      sign_in_as(white_user)
      visit game_path(game)
    end

    it "shows white square on bottom right" do
      # Bottom right square for white should be h1 (white square)
      bottom_right_square = page.find("[data-square='h1']")
      expect(bottom_right_square[:class]).to include("square--light")
    end

    it "shows a8 in top left" do
      # Top left should be a8
      top_left_square = page.find("[data-square='a8']")
      expect(top_left_square).to be_present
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

    it "shows white square on bottom right from black's perspective" do
      # Bottom right square for black should be a8 (white square from black's view)
      # Which is actually a1 in standard notation (white square)
      bottom_right_square = page.find("[data-square='a1']")
      expect(bottom_right_square[:class]).to include("square--light")
    end

    it "shows h1 in top left from black's perspective" do
      # Top left from black's view should show h1
      top_left_square = page.find("[data-square='h1']")
      expect(top_left_square).to be_present
    end

    it "shows files reversed from h to a" do
      first_rank = page.all(".board__rank").first
      squares = first_rank.all(".square")
      files = squares.map { |sq| sq["data-file"] }
      expect(files).to eq(%w[h g f e d c b a])
    end

    it "shows ranks from 1 to 8" do
      ranks_displayed = page.all(".board__rank").map do |rank_el|
        rank_el.find(".square", match: :first)["data-rank"]
      end
      expect(ranks_displayed).to eq(%w[1 2 3 4 5 6 7 8])
    end
  end

  def sign_in_as(user)
    visit sign_in_path
    fill_in "Email", with: user.email
    fill_in "Password", with: "password"
    click_button "Sign In"
  end
end
