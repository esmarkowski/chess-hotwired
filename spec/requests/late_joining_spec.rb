require "rails_helper"

RSpec.describe "Game with late joining black player", type: :request do
  def sign_in_as(user, password: "password")
    post sign_in_path, params: { session: { email: user.email, password: password } }
  end

  it "allows black to move after joining mid-game" do
    white = User.create!(email: "white_late@example.com", password: "password", password_confirmation: "password")
    black = User.create!(email: "black_late@example.com", password: "password", password_confirmation: "password")

    # Create game with only white player
    game = Game.create!(white_user: white, black_user: nil)
    expect(game.black_user_id).to be_nil

    # White makes the first move (e2-e4)
    sign_in_as(white)
    post game_moves_path(game), params: { move: { from: "e2", to: "e4" } }, headers: { "ACCEPT" => "application/json" }
    expect(response).to have_http_status(:ok)

    game.reload
    expect(game.fen).to include(" b ") # Now it's black's turn

    # Black joins the game
    sign_in_as(black)
    post join_game_path(game), params: {}
    expect(response).to have_http_status(:redirect)

    game.reload
    expect(game.black_user_id).to eq(black.id)

    # Black should now be able to query legal moves
    get legal_moves_game_path(game), params: { sq: "e7" }, headers: { "ACCEPT" => "application/json" }
    expect(response).to have_http_status(:ok)

    json = JSON.parse(response.body)
    expect(json["moves"]).not_to be_empty
    expect(json["your_side"]).to eq("black")

    # Black makes a move
    post game_moves_path(game), params: { move: { from: "e7", to: "e5" } }, headers: { "ACCEPT" => "application/json" }
    expect(response).to have_http_status(:ok)

    game.reload
    expect(game.fen).to include(" w ") # Back to white's turn
  end

  it "prevents white from moving on black's turn even if black hasn't joined yet" do
    white = User.create!(email: "white_wait@example.com", password: "password", password_confirmation: "password")

    # Create game with only white player
    game = Game.create!(white_user: white, black_user: nil)

    # White makes a move
    sign_in_as(white)
    post game_moves_path(game), params: { move: { from: "e2", to: "e4" } }, headers: { "ACCEPT" => "application/json" }
    expect(response).to have_http_status(:ok)

    game.reload
    expect(game.fen).to include(" b ") # Now it's black's turn

    # White tries to move again (should fail even though black hasn't joined)
    post game_moves_path(game), params: { move: { from: "d2", to: "d4" } }, headers: { "ACCEPT" => "application/json" }
    expect(response).to have_http_status(:unprocessable_content)
  end
end
