require "rails_helper"

RSpec.describe "Moves", type: :request do
  def sign_in_as(user, password: "password")
    post sign_in_path, params: { session: { email: user.email, password: password } }
  end

  it "rejects a move from a non-player" do
    white = User.create!(email: "white@example.com", password: "password", password_confirmation: "password")
    black = User.create!(email: "black@example.com", password: "password", password_confirmation: "password")
    outsider = User.create!(email: "outsider@example.com", password: "password", password_confirmation: "password")

    game = Game.create!(white_user: white, black_user: black)

    sign_in_as(outsider)

    post game_moves_path(game), params: { move: { from: "e2", to: "e4" } }

    expect(response).to have_http_status(:forbidden)
  end

  it "rejects a move when it's not your turn" do
    white = User.create!(email: "white2@example.com", password: "password", password_confirmation: "password")
    black = User.create!(email: "black2@example.com", password: "password", password_confirmation: "password")

    game = Game.create!(
      white_user: white,
      black_user: black,
      fen: "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR b KQkq - 0 1"
    )

    sign_in_as(white)

    post game_moves_path(game), params: { move: { from: "e2", to: "e4" } }

    expect(response).to have_http_status(422)
    expect(JSON.parse(response.body).fetch("error")).to eq("not your turn")
  end

  it "accepts a legal move and updates the game fen" do
    white = User.create!(email: "white3@example.com", password: "password", password_confirmation: "password")

    game = Game.create!(white_user: white)

    sign_in_as(white)

    expect {
      post game_moves_path(game), params: { move: { from: "e2", to: "e4" } }, headers: { "ACCEPT" => "application/json" }
    }.to change { MoveRecord.count }.by(1)

    expect(response).to have_http_status(:ok)

    game.reload
    expect(game.fen).to include(" b ")
  end

  it "accepts a castling move" do
    white = User.create!(email: "white_castle@example.com", password: "password", password_confirmation: "password")
    game = Game.create!(
      white_user: white,
      fen: "4k3/8/8/8/8/8/8/R3K2R w KQ - 0 1"
    )

    sign_in_as(white)

    post game_moves_path(game), params: { move: { from: "e1", to: "g1" } }, headers: { "ACCEPT" => "application/json" }

    expect(response).to have_http_status(:ok)
    expect(MoveRecord.last.fen_after).to eq("4k3/8/8/8/8/8/8/R4RK1 b - - 1 1")
  end

  it "accepts an en-passant capture" do
    white = User.create!(email: "white_ep@example.com", password: "password", password_confirmation: "password")
    game = Game.create!(
      white_user: white,
      fen: "4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 1"
    )

    sign_in_as(white)

    post game_moves_path(game), params: { move: { from: "e5", to: "d6" } }, headers: { "ACCEPT" => "application/json" }

    expect(response).to have_http_status(:ok)
    expect(MoveRecord.last.fen_after).to eq("4k3/8/3P4/8/8/8/8/4K3 b - - 0 1")
  end

  it "accepts a promotion move" do
    white = User.create!(email: "white_promo@example.com", password: "password", password_confirmation: "password")
    game = Game.create!(
      white_user: white,
      fen: "7k/P7/8/8/8/8/8/7K w - - 0 1"
    )

    sign_in_as(white)

    post game_moves_path(game), params: { move: { from: "a7", to: "a8", promotion: "q" } }, headers: { "ACCEPT" => "application/json" }

    expect(response).to have_http_status(:ok)
    expect(MoveRecord.last.fen_after).to eq("Q6k/8/8/8/8/8/8/7K b - - 0 1")
  end
end
