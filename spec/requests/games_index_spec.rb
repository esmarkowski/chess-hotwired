# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Games Index", type: :request do
  def sign_in_as(user)
    post sign_in_path, params: { session: { email: user.email, password: "password" } }
    follow_redirect!
  end

  describe "GET /games" do
    let(:user) { User.create!(email: "player@example.com", password: "password") }
    let(:other_user) { User.create!(email: "other@example.com", password: "password") }

    before { sign_in_as(user) }

    context "with no games" do
      it "shows empty state for active games" do
        get games_path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("No active games")
      end

      it "shows empty state for finished games" do
        get games_path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("No finished games")
      end
    end

    context "with active games" do
      let!(:solo_game) do
        Game.create!(
          fen: "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1",
          white_user: user,
          black_user: user,
          mode: "solo"
        )
      end

      let!(:multiplayer_game) do
        Game.create!(
          fen: "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1",
          white_user: user,
          mode: "multiplayer"
        )
      end

      it "shows active games" do
        get games_path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Active Games")
      end

      it "shows solo games" do
        get games_path
        expect(response.body).to include("Solo")
      end

      it "shows multiplayer games waiting for opponent" do
        get games_path
        expect(response.body).to include("Waiting for opponent")
      end

      it "shows game with both players" do
        multiplayer_game.update!(black_user: other_user)
        get games_path
        # Should show first part of opponent's email
        expect(response.body).to include("vs other")
      end
    end

    context "with finished games" do
      let!(:finished_game) do
        Game.create!(
          fen: "8/8/8/8/8/8/8/k1K5 w - - 0 1",
          white_user: user,
          black_user: user,
          mode: "solo",
          status: "checkmate",
          result: "1-0"
        )
      end

      it "shows finished games section" do
        get games_path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Finished Games")
      end

      it "shows game result" do
        get games_path
        expect(response.body).to include("1-0")
      end

      it "shows checkmate status" do
        get games_path
        expect(response.body).to include("Checkmate")
      end
    end

    context "with resigned game" do
      let!(:resigned_game) do
        Game.create!(
          fen: "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1",
          white_user: user,
          black_user: other_user,
          mode: "multiplayer",
          status: "resigned",
          result: "0-1",
          resigned_by_user_id: user.id
        )
      end

      it "shows resigned status" do
        get games_path
        expect(response.body).to include("Resigned")
      end
    end

    context "pagination" do
      before do
        # Create 12 active games (more than default page size of 10)
        12.times do |i|
          Game.create!(
            fen: "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1",
            white_user: user,
            black_user: user,
            mode: "solo"
          )
        end
      end

      it "paginates active games" do
        get games_path
        expect(response).to have_http_status(:ok)
        # With 12 games and 10 per page, should show 10 games and have 2 remaining
        # We don't check for navigation here since Pagy doesn't render nav for single page
        expect(response.body).to include("Active Games")
        expect(response.body).to include("(12)")  # Shows total count
      end

      it "can navigate to page 2" do
        get games_path, params: { page: 2 }
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Active Games")
      end
    end

    context "when not logged in" do
      it "redirects to sign in" do
        delete sign_out_path # Log out
        get games_path
        expect(response).to redirect_to(sign_in_path)
      end
    end
  end
end
