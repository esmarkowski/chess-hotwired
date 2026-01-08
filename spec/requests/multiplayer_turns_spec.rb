require "rails_helper"

RSpec.describe "Multiplayer turns", type: :request do
  def sign_in_as(user, password: "password")
    post sign_in_path, params: { session: { email: user.email, password: password } }
  end

  it "allows white to move on white's turn" do
    white = User.create!(email: "white@mp.com", password: "password", password_confirmation: "password")
    black = User.create!(email: "black@mp.com", password: "password", password_confirmation: "password")

    game = Game.create!(white_user: white, black_user: black)

    sign_in_as(white)

    get legal_moves_game_path(game), params: { sq: "e2" }, headers: { "ACCEPT" => "application/json" }

    expect(response).to have_http_status(:ok)

    json = JSON.parse(response.body)
    expect(json["moves"]).not_to be_empty
  end

  it "prevents black from moving on white's turn" do
    white = User.create!(email: "white2@mp.com", password: "password", password_confirmation: "password")
    black = User.create!(email: "black2@mp.com", password: "password", password_confirmation: "password")

    game = Game.create!(white_user: white, black_user: black)

    sign_in_as(black)

    get legal_moves_game_path(game), params: { sq: "e7" }, headers: { "ACCEPT" => "application/json" }

    expect(response).to have_http_status(:ok)

    json = JSON.parse(response.body)
    # Black can see legal moves for their pieces, but can't move them
    expect(json["moves"]).not_to be_empty # Black pawn at e7 has legal moves
    expect(json["can_move"]).to be false # But black can't move on white's turn
    expect(json["piece_side"]).to eq("black")
  end

  it "allows black to move on black's turn" do
    white = User.create!(email: "white3@mp.com", password: "password", password_confirmation: "password")
    black = User.create!(email: "black3@mp.com", password: "password", password_confirmation: "password")

    # After white's first move (e2-e4), it's black's turn
    game = Game.create!(white_user: white, black_user: black, fen: "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1")

    sign_in_as(black)

    get legal_moves_game_path(game), params: { sq: "e7" }, headers: { "ACCEPT" => "application/json" }

    expect(response).to have_http_status(:ok)

    json = JSON.parse(response.body)
    expect(json["moves"]).not_to be_empty
  end

  it "prevents white from moving on black's turn" do
    white = User.create!(email: "white4@mp.com", password: "password", password_confirmation: "password")
    black = User.create!(email: "black4@mp.com", password: "password", password_confirmation: "password")

    # After white's first move (e2-e4), it's black's turn
    game = Game.create!(white_user: white, black_user: black, fen: "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1")

    sign_in_as(white)

    # Try clicking a white piece that can move (d2 pawn)
    get legal_moves_game_path(game), params: { sq: "d2" }, headers: { "ACCEPT" => "application/json" }

    expect(response).to have_http_status(:ok)

    json = JSON.parse(response.body)
    expect(json["moves"]).not_to be_empty # d2 pawn has legal moves
    expect(json["can_move"]).to be false # But white can't move on black's turn
  end

  it "allows viewing opponent's piece legal moves" do
    white = User.create!(email: "white5@mp.com", password: "password", password_confirmation: "password")
    black = User.create!(email: "black5@mp.com", password: "password", password_confirmation: "password")

    game = Game.create!(white_user: white, black_user: black)

    # White views black's pawn moves
    sign_in_as(white)

    get legal_moves_game_path(game), params: { sq: "e7" }, headers: { "ACCEPT" => "application/json" }

    expect(response).to have_http_status(:ok)

    json = JSON.parse(response.body)
    expect(json["moves"]).not_to be_empty # Can see black's pawn can move
    expect(json["piece_side"]).to eq("black")
    expect(json["your_side"]).to eq("white")
    expect(json["can_move"]).to be false # But can't actually move it
  end
end
