require "rails_helper"

RSpec.describe "LegalMoves", type: :request do
  def sign_in_as(user, password: "password")
    post sign_in_path, params: { session: { email: user.email, password: password } }
  end

  it "rejects legal-moves requests from a non-player" do
    white = User.create!(email: "white_lm@example.com", password: "password", password_confirmation: "password")
    black = User.create!(email: "black_lm@example.com", password: "password", password_confirmation: "password")
    outsider = User.create!(email: "outsider_lm@example.com", password: "password", password_confirmation: "password")

    game = Game.create!(white_user: white, black_user: black)

    sign_in_as(outsider)

    get legal_moves_game_path(game), params: { sq: "e2" }, headers: { "ACCEPT" => "application/json" }

    expect(response).to have_http_status(:forbidden)
    expect(JSON.parse(response.body).fetch("error")).to eq("not a player")
  end

  it "returns castling squares from the king when available" do
    white = User.create!(email: "white_lm_castle@example.com", password: "password", password_confirmation: "password")
    game = Game.create!(white_user: white, fen: "4k3/8/8/8/8/8/8/R3K2R w KQ - 0 1")

    sign_in_as(white)

    get legal_moves_game_path(game), params: { sq: "e1" }, headers: { "ACCEPT" => "application/json" }

    expect(response).to have_http_status(:ok)

    json = JSON.parse(response.body)
    tos = json.fetch("moves").map { |m| m.fetch("to") }

    expect(tos).to include("g1", "c1")
  end

  it "returns en-passant target squares when available" do
    white = User.create!(email: "white_lm_ep@example.com", password: "password", password_confirmation: "password")
    game = Game.create!(white_user: white, fen: "4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 1")

    sign_in_as(white)

    get legal_moves_game_path(game), params: { sq: "e5" }, headers: { "ACCEPT" => "application/json" }

    expect(response).to have_http_status(:ok)

    json = JSON.parse(response.body)
    tos = json.fetch("moves").map { |m| m.fetch("to") }

    expect(tos).to include("d6")
  end

  it "returns promotion variants as distinct moves" do
    white = User.create!(email: "white_lm_promo@example.com", password: "password", password_confirmation: "password")
    game = Game.create!(white_user: white, fen: "7k/P7/8/8/8/8/8/7K w - - 0 1")

    sign_in_as(white)

    get legal_moves_game_path(game), params: { sq: "a7" }, headers: { "ACCEPT" => "application/json" }

    expect(response).to have_http_status(:ok)

    json = JSON.parse(response.body)

    promotions = json.fetch("moves").select { |m| m.fetch("to") == "a8" }.map { |m| m["promotion"] }

    expect(promotions).to match_array(%w[q r b n])
  end
end
