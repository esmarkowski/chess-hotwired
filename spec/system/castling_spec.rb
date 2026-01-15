require "rails_helper"

RSpec.describe "Castling", type: :system do
  let(:white_user) { User.create!(email: "white@example.com", password: "password") }
  let(:black_user) { User.create!(email: "black@example.com", password: "password") }

  context "white kingside castling" do
    # Minimal position where both O-O and O-O-O are legal for white.
    let(:game) { Game.create!(white_user: white_user, black_user: black_user, fen: "r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1") }

    before do
      sign_in_as(white_user)
      visit game_path(game)

      # Sanity: we must be running real JS for Stimulus-driven moves.
      expect(page).to have_css("[data-controller~='board']", wait: 5)
      stimulus_running = page.evaluate_script("!!window.Stimulus")
      expect(stimulus_running).to eq(true), "Expected window.Stimulus to be present (JS not running / assets not loading?)"

      board_controller_present = page.evaluate_script(
        "(function(){var el=document.querySelector(\"[data-controller~='board']\"); var app=window.Stimulus; return !!(el && app && app.getControllerForElementAndIdentifier && app.getControllerForElementAndIdentifier(el, 'board'));})()"
      )
      expect(board_controller_present).to eq(true), "Expected Stimulus 'board' controller to be connected"
    end

    it "shows O-O notation in moves list after castling" do
      # Click king on e1
      find("[data-square='e1']").click

      # If this fails, the Stimulus controller isn't responding to clicks.
      expect(page).to have_css("[data-square='e1'].square--selected", wait: 2)

      # Guard: if this fails, the UI cannot ever mark legal targets.
      legal_moves_response = page.evaluate_async_script(<<~JS)
        const done = arguments[0];
        const shareHash = #{game.share_hash.to_json};
        fetch(`/games/${shareHash}/legal_moves?sq=e1`, {
          headers: { Accept: "application/json" },
          credentials: "same-origin"
        }).then(async (resp) => {
          const contentType = resp.headers.get("content-type");
          const body = await resp.text();
          done({ status: resp.status, contentType: contentType, body: body.slice(0, 200) });
        }).catch((e) => done({ error: String(e) }));
      JS
      expect(legal_moves_response["status"]).to eq(200),
        "Expected /legal_moves to return 200 JSON. Got: #{legal_moves_response.inspect}"

      # Wait for g1 to become a legal destination (async fetch)
      expect(page).to have_css("[data-square='g1'].square--legal", wait: 5)

      # Click g1 to castle
      find("[data-square='g1']").click

      # Check moves list shows O-O
      expect(page).to have_css("##{dom_id(game, :moves)}", text: "O-O", wait: 5, visible: :all)
    end
  end

  context "white queenside castling" do
    # Minimal position where both O-O and O-O-O are legal for white.
    let(:game) { Game.create!(white_user: white_user, black_user: black_user, fen: "r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1") }

    before do
      sign_in_as(white_user)
      visit game_path(game)

      # Sanity: we must be running real JS for Stimulus-driven moves.
      expect(page).to have_css("[data-controller~='board']", wait: 5)
      stimulus_running = page.evaluate_script("!!window.Stimulus")
      expect(stimulus_running).to eq(true), "Expected window.Stimulus to be present (JS not running / assets not loading?)"

      board_controller_present = page.evaluate_script(
        "(function(){var el=document.querySelector(\"[data-controller~='board']\"); var app=window.Stimulus; return !!(el && app && app.getControllerForElementAndIdentifier && app.getControllerForElementAndIdentifier(el, 'board'));})()"
      )
      expect(board_controller_present).to eq(true), "Expected Stimulus 'board' controller to be connected"
    end

    it "shows O-O-O notation in moves list after castling" do
      # Click king on e1
      find("[data-square='e1']").click

      # Guard: if this fails, the UI cannot ever mark legal targets.
      legal_moves_response = page.evaluate_async_script(<<~JS)
        const done = arguments[0];
        const shareHash = #{game.share_hash.to_json};
        fetch(`/games/${shareHash}/legal_moves?sq=e1`, {
          headers: { Accept: "application/json" },
          credentials: "same-origin"
        }).then(async (resp) => {
          const contentType = resp.headers.get("content-type");
          const body = await resp.text();
          done({ status: resp.status, contentType: contentType, body: body.slice(0, 200) });
        }).catch((e) => done({ error: String(e) }));
      JS
      expect(legal_moves_response["status"]).to eq(200),
        "Expected /legal_moves to return 200 JSON. Got: #{legal_moves_response.inspect}"

      # Wait for c1 to become a legal destination (async fetch)
      expect(page).to have_css("[data-square='c1'].square--legal", wait: 5)

      # Click c1 to castle queenside
      find("[data-square='c1']").click

      # Check moves list shows O-O-O
      expect(page).to have_css("##{dom_id(game, :moves)}", text: "O-O-O", wait: 5, visible: :all)
    end
  end

  def dom_id(record, prefix = nil)
    ActionView::RecordIdentifier.dom_id(record, prefix)
  end
end
