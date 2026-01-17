require "rails_helper"

RSpec.describe "Persisted UI options", type: :system do
  let(:user) { User.create!(email: "ui_options@example.com", password: "password") }
  let(:game) { Game.create!(white_user: user) }

  def wait_for_network_idle
    page.driver.wait_for_network_idle if page.driver.respond_to?(:wait_for_network_idle)
  end

  def open_options_menu
    find('button[aria-label="Options"]').click
    expect(page).to have_css('[data-share-target="menu"]:not(.hidden)')
  end

  it "defaults to moves/coordinates off and unflipped, and restores after reload" do
    sign_in_as(user)
    visit game_path(game)

    expect(page).to have_css('[data-controller="board"]')

    expect(page).to have_css('[data-share-target="moves"].hidden', visible: :all)

    board = find('[data-controller="board"]')
    expect(board[:class]).not_to include("board--show-coordinates")
    expect(board["data-viewer-side"]).to eq("white")

    open_options_menu
    click_button "Moves"
    expect(page).to have_css('[data-share-target="moves"]:not(.hidden)')
    wait_for_network_idle

    open_options_menu
    click_button "Coordinates"
    board = find('[data-controller="board"]')
    expect(board[:class]).to include("board--show-coordinates")
    wait_for_network_idle

    open_options_menu
    click_button "Flip board"
    board = find('[data-controller="board"]')
    expect(board["data-viewer-side"]).to eq("black")
    wait_for_network_idle

    visit current_url

    expect(page).to have_css('[data-share-target="moves"]:not(.hidden)', visible: :all)
    board = find('[data-controller="board"]')
    expect(board[:class]).to include("board--show-coordinates")
    expect(board["data-viewer-side"]).to eq("black")
  end
end
