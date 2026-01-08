require "rails_helper"

RSpec.describe "Same user cannot play both sides in multiplayer", type: :request do
  def sign_in_as(user, password: "password")
    post sign_in_path, params: { session: { email: user.email, password: password } }
  end

  it "prevents the white player from joining as black" do
    user = User.create!(email: "same_user@example.com", password: "password", password_confirmation: "password")

    # Create game with this user as white
    game = Game.create!(white_user: user, black_user: nil)

    sign_in_as(user)

    # Try to join as black (should fail because user is already white)
    post join_game_path(game), params: {}

    expect(response).to have_http_status(:redirect)
    follow_redirect!
    expect(response.body).to include("You are already the white player")

    game.reload
    expect(game.black_user_id).to be_nil
  end

  it "correctly handles multiplayer game where both players are different users" do
    white = User.create!(email: "white_diff@example.com", password: "password", password_confirmation: "password")
    black = User.create!(email: "black_diff@example.com", password: "password", password_confirmation: "password")

    game = Game.create!(white_user: white, black_user: black)

    # White's turn
    sign_in_as(white)
    get legal_moves_game_path(game), params: { sq: "e2" }, headers: { "ACCEPT" => "application/json" }
    expect(response).to have_http_status(:ok)
    json = JSON.parse(response.body)
    expect(json["your_side"]).to eq("white")
    expect(json["moves"]).not_to be_empty

    # Black should not be able to move
    sign_in_as(black)
    get legal_moves_game_path(game), params: { sq: "e7" }, headers: { "ACCEPT" => "application/json" }
    expect(response).to have_http_status(:ok)
    json = JSON.parse(response.body)
    expect(json["your_side"]).to eq("black")
    expect(json["moves"]).not_to be_empty # Can see their pieces' moves
    expect(json["can_move"]).to be false # But can't move them yet
  end
end
