require "rails_helper"

RSpec.describe "Persisted UI options", type: :system do
  let(:user) { User.create!(email: "ui_options@example.com", password: "password") }
  let(:game) { Game.create!(white_user: user) }

  def open_options_menu
    find('button[aria-label="Options"]').click
    expect(page).to have_css('[data-share-target="menu"]:not(.hidden)')
  end

  it "defaults to moves/coordinates off and unflipped, and restores after reload" do
    sign_in_as(user)
    visit game_path(game)
    sleep 0.5

    expect(page).to have_css('[data-share-target="moves"].hidden', visible: :all)

    board = find('[data-controller="board"]')
    expect(board[:class]).not_to include("board--show-coordinates")
    expect(board["data-viewer-side"]).to eq("white")

    open_options_menu
    click_button "Moves"
    expect(page).to have_css('[data-share-target="moves"]:not(.hidden)')

    open_options_menu
    click_button "Coordinates"
    board = find('[data-controller="board"]')
    expect(board[:class]).to include("board--show-coordinates")

    open_options_menu
    click_button "Flip board"
    sleep 0.2
    board = find('[data-controller="board"]')
    expect(board["data-viewer-side"]).to eq("black")

    visit current_url
    sleep 0.5

    expect(page).to have_css('[data-share-target="moves"]:not(.hidden)')
    board = find('[data-controller="board"]')
    expect(board[:class]).to include("board--show-coordinates")
    expect(board["data-viewer-side"]).to eq("black")
  end
end
