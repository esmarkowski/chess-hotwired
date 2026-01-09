require "rails_helper"

RSpec.describe "Multiplayer full game flow", type: :request do
  def sign_in_as(user, password: "password")
    post sign_in_path, params: { session: { email: user.email, password: password } }
  end

  it "allows both players to alternate moves" do
    white = User.create!(email: "white_flow@example.com", password: "password", password_confirmation: "password")
    black = User.create!(email: "black_flow@example.com", password: "password", password_confirmation: "password")

    game = Game.create!(white_user: white, black_user: black)

    # White's turn - white makes a move
    sign_in_as(white)
    post game_moves_path(game), params: { move: { from: "e2", to: "e4" } }, headers: { "ACCEPT" => "application/json" }
    expect(response).to have_http_status(:ok)

    game.reload
    expect(game.fen).to include(" b ") # Now it's black's turn

    # White tries to move again (should fail)
    post game_moves_path(game), params: { move: { from: "d2", to: "d4" } }, headers: { "ACCEPT" => "application/json" }
    expect(response).to have_http_status(:unprocessable_content)

    # Black's turn - black makes a move
    sign_in_as(black)
    post game_moves_path(game), params: { move: { from: "e7", to: "e5" } }, headers: { "ACCEPT" => "application/json" }
    expect(response).to have_http_status(:ok)

    game.reload
    expect(game.fen).to include(" w ") # Now it's white's turn

    # Black tries to move again (should fail)
    post game_moves_path(game), params: { move: { from: "d7", to: "d5" } }, headers: { "ACCEPT" => "application/json" }
    expect(response).to have_http_status(:unprocessable_content)

    # White's turn again
    sign_in_as(white)
    post game_moves_path(game), params: { move: { from: "g1", to: "f3" } }, headers: { "ACCEPT" => "application/json" }
    expect(response).to have_http_status(:ok)

    game.reload
    expect(game.fen).to include(" b ") # Back to black's turn
  end

  it "allows black to query legal moves on black's turn" do
    white = User.create!(email: "white_query@example.com", password: "password", password_confirmation: "password")
    black = User.create!(email: "black_query@example.com", password: "password", password_confirmation: "password")

    # After white's move (e2-e4), it's black's turn
    game = Game.create!(white_user: white, black_user: black, fen: "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1")

    sign_in_as(black)

    # Black queries legal moves for black pawn
    get legal_moves_game_path(game), params: { sq: "e7" }, headers: { "ACCEPT" => "application/json" }
    expect(response).to have_http_status(:ok)

    json = JSON.parse(response.body)
    expect(json["moves"]).not_to be_empty
    expect(json["moves"].map { |m| m["to"] }).to include("e6", "e5")
  end

  it "prevents white from querying legal moves on black's turn" do
    white = User.create!(email: "white_prevent@example.com", password: "password", password_confirmation: "password")
    black = User.create!(email: "black_prevent@example.com", password: "password", password_confirmation: "password")

    # After white's move (e2-e4), it's black's turn
    game = Game.create!(white_user: white, black_user: black, fen: "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1")

    sign_in_as(white)

    # White can see their pieces' legal moves but can't move them
    get legal_moves_game_path(game), params: { sq: "d2" }, headers: { "ACCEPT" => "application/json" }
    expect(response).to have_http_status(:ok)

    json = JSON.parse(response.body)
    expect(json["moves"]).not_to be_empty # Can see the moves
    expect(json["can_move"]).to be false # But can't execute them
  end
end
