require "rails_helper"

RSpec.describe "Solo mode", type: :request do
  def sign_in_as(user, password: "password")
    post sign_in_path, params: { session: { email: user.email, password: password } }
  end

  it "allows player to move white pieces at start" do
    user = User.create!(email: "solo@example.com", password: "password", password_confirmation: "password")
    game = Game.create!(white_user: user, black_user: user) # Solo game

    sign_in_as(user)

    get legal_moves_game_path(game), params: { sq: "e2" }, headers: { "ACCEPT" => "application/json" }

    expect(response).to have_http_status(:ok)

    json = JSON.parse(response.body)
    expect(json["moves"]).not_to be_empty
  end

  it "allows player to move black pieces after white moves" do
    user = User.create!(email: "solo2@example.com", password: "password", password_confirmation: "password")
    # After white's move (e2-e4), it's black's turn
    game = Game.create!(white_user: user, black_user: user, fen: "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1")

    sign_in_as(user)

    get legal_moves_game_path(game), params: { sq: "e7" }, headers: { "ACCEPT" => "application/json" }

    expect(response).to have_http_status(:ok)

    json = JSON.parse(response.body)
    expect(json["moves"]).not_to be_empty
  end

  it "allows full move sequence in solo mode" do
    user = User.create!(email: "solo3@example.com", password: "password", password_confirmation: "password")
    game = Game.create!(white_user: user, black_user: user)

    sign_in_as(user)

    # White moves e2-e4
    post game_moves_path(game), params: { move: { from: "e2", to: "e4" } }, headers: { "ACCEPT" => "application/json" }
    expect(response).to have_http_status(:ok)

    game.reload
    expect(game.fen).to include(" b ") # Black's turn

    # Black moves e7-e5
    post game_moves_path(game), params: { move: { from: "e7", to: "e5" } }, headers: { "ACCEPT" => "application/json" }
    expect(response).to have_http_status(:ok)

    game.reload
    expect(game.fen).to include(" w ") # White's turn
  end
end
