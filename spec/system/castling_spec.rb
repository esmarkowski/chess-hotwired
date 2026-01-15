require "rails_helper"

RSpec.describe "Castling", type: :system do
  let(:white_user) { User.create!(email: "white@example.com", password: "password") }
  let(:black_user) { User.create!(email: "black@example.com", password: "password") }

  context "white kingside castling" do
    # FEN with clear kingside path
    let(:game) { Game.create!(white_user: white_user, black_user: black_user, fen: "r1bqk2r/pppp1ppp/2n2n2/2b1p3/2B1P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 4 4") }

    before do
      sign_in_as(white_user)
      visit game_path(game)
      # Show moves list
      page.execute_script("document.querySelector('[data-share-target=\"moves\"]')?.classList.remove('hidden')")
      sleep 0.3
    end

    it "shows O-O notation in moves list after castling" do
      # Click king on e1
      find("[data-square='e1']").click
      # Click g1 to castle
      find("[data-square='g1']").click

      # Wait for Turbo Stream to update moves list
      sleep 1

      # Check moves list shows O-O
      expect(page).to have_css("##{dom_id(game, :moves)}", wait: 2)
      within "##{dom_id(game, :moves)}" do
        expect(page).to have_content("O-O")
      end
    end
  end

  context "white queenside castling" do
    # FEN with clear queenside path
    let(:game) { Game.create!(white_user: white_user, black_user: black_user, fen: "r1bqkb1r/pppp1ppp/2n2n2/4p3/2B1P3/3P1N2/PPP2PPP/RNBQK2R w KQkq - 0 4") }

    before do
      sign_in_as(white_user)
      visit game_path(game)
      # Show moves list
      page.execute_script("document.querySelector('[data-share-target=\"moves\"]')?.classList.remove('hidden')")
      sleep 0.3
    end

    it "shows O-O-O notation in moves list after castling" do
      # Click king on e1
      find("[data-square='e1']").click
      # Click c1 to castle queenside
      find("[data-square='c1']").click

      # Wait for Turbo Stream to update moves list
      sleep 1

      # Check moves list shows O-O-O
      expect(page).to have_css("##{dom_id(game, :moves)}", wait: 2)
      within "##{dom_id(game, :moves)}" do
        expect(page).to have_content("O-O-O")
      end
    end
  end

  def dom_id(record, prefix = nil)
    ActionView::RecordIdentifier.dom_id(record, prefix)
  end
end
