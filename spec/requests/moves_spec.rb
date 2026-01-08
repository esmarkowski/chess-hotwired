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

    post game_moves_path(game), params: { move: { from: "e2", to: "e4" } }, as: :json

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

    post game_moves_path(game), params: { move: { from: "e2", to: "e4" } }, as: :json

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

  it "records captured pieces for regular captures" do
    white = User.create!(email: "white_capture@example.com", password: "password", password_confirmation: "password")
    # Position: White pawn on d4, Black pawn on e5
    game = Game.create!(
      white_user: white,
      fen: "rnbqkbnr/pppp1ppp/8/4p3/3P4/8/PPP1PPPP/RNBQKBNR w KQkq e6 0 2"
    )

    sign_in_as(white)

    # White pawn captures black pawn on e5
    post game_moves_path(game), params: { move: { from: "d4", to: "e5" } }, headers: { "ACCEPT" => "application/json" }

    expect(response).to have_http_status(:ok)
    move_record = MoveRecord.last
    expect(move_record.captured_piece).to eq("p")
  end

  it "records captured pieces for en passant" do
    white = User.create!(email: "white_ep_capture@example.com", password: "password", password_confirmation: "password")
    game = Game.create!(
      white_user: white,
      fen: "4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 1"
    )

    sign_in_as(white)

    # White pawn captures black pawn en passant
    post game_moves_path(game), params: { move: { from: "e5", to: "d6" } }, headers: { "ACCEPT" => "application/json" }

    expect(response).to have_http_status(:ok)
    move_record = MoveRecord.last
    expect(move_record.captured_piece).to eq("p")
  end

  it "leaves captured_piece blank when no capture occurs" do
    white = User.create!(email: "white_no_capture@example.com", password: "password", password_confirmation: "password")
    game = Game.create!(white_user: white)

    sign_in_as(white)

    post game_moves_path(game), params: { move: { from: "e2", to: "e4" } }, headers: { "ACCEPT" => "application/json" }

    expect(response).to have_http_status(:ok)
    move_record = MoveRecord.last
    expect(move_record.captured_piece).to eq("")
  end

  describe "move context tracking" do
    it "records check on a move that puts opponent in check" do
      white = User.create!(email: "white_check@example.com", password: "password", password_confirmation: "password")
      # Simple position: white rook can give check by moving to e8
      game = Game.create!(
        white_user: white,
        fen: "3k4/8/8/8/8/8/8/4R3 w - - 0 1"
      )

      sign_in_as(white)

      # Re8+ gives check
      post game_moves_path(game), params: { move: { from: "e1", to: "e8" } }, headers: { "ACCEPT" => "application/json" }

      expect(response).to have_http_status(:ok)
      move_record = MoveRecord.last
      expect(move_record.is_check).to eq(true)
      expect(move_record.is_checkmate).to eq(false)
      expect(move_record.display_notation).to eq("e1e8+")
    end

    it "records checkmate on a back rank mate" do
      white = User.create!(email: "white_checkmate@example.com", password: "password", password_confirmation: "password")
      # Position where white rook can deliver back rank checkmate
      game = Game.create!(
        white_user: white,
        fen: "6k1/5ppp/8/8/8/8/5PPP/4R1K1 w - - 0 1"
      )

      sign_in_as(white)

      # Re8# is back rank checkmate
      post game_moves_path(game), params: { move: { from: "e1", to: "e8" } }, headers: { "ACCEPT" => "application/json" }

      expect(response).to have_http_status(:ok)
      move_record = MoveRecord.last
      expect(move_record.is_checkmate).to eq(true)
      expect(move_record.is_check).to eq(true)
      expect(move_record.display_notation).to eq("e1e8#")
      expect(game.reload.status).to eq("checkmate")
    end

    it "records stalemate" do
      white = User.create!(email: "white_stalemate@example.com", password: "password", password_confirmation: "password")
      # Position where Qg6 causes stalemate
      game = Game.create!(
        white_user: white,
        fen: "5k2/5P2/4K3/8/8/8/8/6Q1 w - - 0 1"
      )

      sign_in_as(white)

      # Qg6 causes stalemate
      post game_moves_path(game), params: { move: { from: "g1", to: "g6" } }, headers: { "ACCEPT" => "application/json" }

      expect(response).to have_http_status(:ok)
      move_record = MoveRecord.last
      expect(move_record.is_stalemate).to eq(true)
      expect(move_record.is_check).to eq(false)
      expect(move_record.is_checkmate).to eq(false)
      expect(game.reload.status).to eq("stalemate")
    end

    it "records kingside castling" do
      white = User.create!(email: "white_ks_castle@example.com", password: "password", password_confirmation: "password")
      game = Game.create!(
        white_user: white,
        fen: "4k3/8/8/8/8/8/8/R3K2R w KQ - 0 1"
      )

      sign_in_as(white)

      post game_moves_path(game), params: { move: { from: "e1", to: "g1" } }, headers: { "ACCEPT" => "application/json" }

      expect(response).to have_http_status(:ok)
      move_record = MoveRecord.last
      expect(move_record.castling_side).to eq("kingside")
      expect(move_record.display_notation).to eq("O-O")
    end

    it "records queenside castling" do
      white = User.create!(email: "white_qs_castle@example.com", password: "password", password_confirmation: "password")
      game = Game.create!(
        white_user: white,
        fen: "4k3/8/8/8/8/8/8/R3K2R w KQ - 0 1"
      )

      sign_in_as(white)

      post game_moves_path(game), params: { move: { from: "e1", to: "c1" } }, headers: { "ACCEPT" => "application/json" }

      expect(response).to have_http_status(:ok)
      move_record = MoveRecord.last
      expect(move_record.castling_side).to eq("queenside")
      expect(move_record.display_notation).to eq("O-O-O")
    end

    it "records en passant captures" do
      white = User.create!(email: "white_ep_context@example.com", password: "password", password_confirmation: "password")
      game = Game.create!(
        white_user: white,
        fen: "4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 1"
      )

      sign_in_as(white)

      post game_moves_path(game), params: { move: { from: "e5", to: "d6" } }, headers: { "ACCEPT" => "application/json" }

      expect(response).to have_http_status(:ok)
      move_record = MoveRecord.last
      expect(move_record.is_en_passant).to eq(true)
      expect(move_record.display_notation).to eq("e.p.")
    end

    it "records castling with check" do
      white = User.create!(email: "white_castle_check@example.com", password: "password", password_confirmation: "password")
      # Position where O-O gives check (rook ends up on f1 checking king on f8)
      game = Game.create!(
        white_user: white,
        fen: "5k2/8/8/8/8/8/8/R3K2R w KQ - 0 1"
      )

      sign_in_as(white)

      post game_moves_path(game), params: { move: { from: "e1", to: "g1" } }, headers: { "ACCEPT" => "application/json" }

      expect(response).to have_http_status(:ok)
      move_record = MoveRecord.last
      expect(move_record.castling_side).to eq("kingside")
      expect(move_record.is_check).to eq(true)
      expect(move_record.display_notation).to eq("O-O+")
    end
  end
end
