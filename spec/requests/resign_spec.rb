require 'rails_helper'

RSpec.describe "Game Resign", type: :request do
  let(:white_user) { User.create!(email: "white@example.com", password: "password123") }
  let(:black_user) { User.create!(email: "black@example.com", password: "password123") }
  let(:game) { Game.create!(white_user: white_user, black_user: black_user) }

  def sign_in_as(user)
    post sign_in_path, params: { session: { email: user.email, password: "password123" } }
  end

  describe "POST /games/:id/resign" do
    context "when white player resigns" do
      before { sign_in_as(white_user) }

      it "sets game status to resigned" do
        post resign_game_path(game)
        game.reload
        expect(game.resigned?).to be true
      end

      it "records who resigned" do
        post resign_game_path(game)
        game.reload
        expect(game.resigned_by_user_id).to eq(white_user.id)
      end

      it "sets result to 0-1" do
        post resign_game_path(game)
        game.reload
        expect(game.result).to eq("0-1")
      end

      it "redirects to game page with notice" do
        post resign_game_path(game)
        expect(response).to redirect_to(game_path(game))
        follow_redirect!
        expect(response.body).to include("You have resigned")
      end
    end

    context "when black player resigns" do
      before { sign_in_as(black_user) }

      it "sets game status to resigned" do
        post resign_game_path(game)
        game.reload
        expect(game.resigned?).to be true
      end

      it "records who resigned" do
        post resign_game_path(game)
        game.reload
        expect(game.resigned_by_user_id).to eq(black_user.id)
      end

      it "sets result to 1-0" do
        post resign_game_path(game)
        game.reload
        expect(game.result).to eq("1-0")
      end
    end

    context "when non-player tries to resign" do
      let(:other_user) { User.create!(email: "other@example.com", password: "password123") }

      before { sign_in_as(other_user) }

      it "does not change game status" do
        expect {
          post resign_game_path(game)
          game.reload
        }.not_to change(game, :status)
      end

      it "redirects with error message" do
        post resign_game_path(game)
        expect(response).to redirect_to(game_path(game))
        follow_redirect!
        expect(response.body).to include("You are not a player in this game")
      end
    end

    context "when game is already over" do
      before do
        sign_in_as(white_user)
        game.update!(status: :checkmate, result: "0-1")
      end

      it "does not change resigned_by_user_id" do
        expect {
          post resign_game_path(game)
          game.reload
        }.not_to change(game, :resigned_by_user_id)
      end

      it "redirects with error message" do
        post resign_game_path(game)
        expect(response).to redirect_to(game_path(game))
        follow_redirect!
        expect(response.body).to include("Game is already over")
      end
    end

    context "when not logged in" do
      it "redirects to sign in page" do
        post resign_game_path(game)
        expect(response).to redirect_to(sign_in_path)
      end
    end
  end
end
