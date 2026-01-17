require "rails_helper"

RSpec.describe "Fork requests", type: :request do
  def turbo_stream_headers
    { "ACCEPT" => "text/vnd.turbo-stream.html" }
  end

  it "rejects fork creation from a non-player in multiplayer" do
    white = User.create!(email: "fork_white_np@example.com", password: "password", password_confirmation: "password")
    black = User.create!(email: "fork_black_np@example.com", password: "password", password_confirmation: "password")
    outsider = User.create!(email: "fork_outsider_np@example.com", password: "password", password_confirmation: "password")

    game = Game.create!(white_user: white, black_user: black)
    move_record = MoveRecord.create!(
      game: game,
      user: white,
      ply: 1,
      uci: "e2e4",
      fen_after: "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1"
    )

    sign_in_as(outsider)

    post game_fork_requests_path(game), params: { move_record_id: move_record.id }, headers: turbo_stream_headers

    expect(response).to have_http_status(:forbidden)
  end

  it "creates a pending fork request in multiplayer and responds with a notice modal" do
    white = User.create!(email: "fork_white_create@example.com", password: "password", password_confirmation: "password")
    black = User.create!(email: "fork_black_create@example.com", password: "password", password_confirmation: "password")

    game = Game.create!(white_user: white, black_user: black)
    move_record = MoveRecord.create!(
      game: game,
      user: white,
      ply: 1,
      uci: "e2e4",
      fen_after: "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1"
    )

    sign_in_as(white)

    expect {
      post game_fork_requests_path(game), params: { move_record_id: move_record.id }, headers: turbo_stream_headers
    }.to change { ForkRequest.count }.by(1)

    fork_request = ForkRequest.last
    expect(fork_request).to be_pending
    expect(fork_request.source_game_id).to eq(game.id)
    expect(fork_request.source_move_record_id).to eq(move_record.id)
    expect(fork_request.requester_id).to eq(white.id)
    expect(fork_request.opponent_id).to eq(black.id)
    expect(fork_request.source_fen).to eq(move_record.fen_after)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Fork request sent")
  end

  it "forks immediately into a solo game when there is no opponent" do
    white = User.create!(email: "fork_white_solo@example.com", password: "password", password_confirmation: "password")

    game = Game.create!(white_user: white, black_user: nil)
    move_record = MoveRecord.create!(
      game: game,
      user: white,
      ply: 1,
      uci: "e2e4",
      fen_after: "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1"
    )

    sign_in_as(white)

    expect {
      post game_fork_requests_path(game), params: { move_record_id: move_record.id }, headers: turbo_stream_headers
    }.to change { Game.count }.by(1)
      .and change { ForkRequest.count }.by(0)

    forked_game = Game.order(:created_at).last
    expect(forked_game).to be_solo
    expect(forked_game.white_user_id).to eq(white.id)
    expect(forked_game.black_user_id).to eq(white.id)
    expect(forked_game.fen).to eq(move_record.fen_after)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("data-controller=\"turbo-visit\"")
    expect(response.body).to include(game_path(forked_game))
  end

  it "accepts a fork request, creates the forked game from fen_after, and redirects both players" do
    white = User.create!(email: "fork_white_accept@example.com", password: "password", password_confirmation: "password")
    black = User.create!(email: "fork_black_accept@example.com", password: "password", password_confirmation: "password")

    game = Game.create!(white_user: white, black_user: black)
    move_record = MoveRecord.create!(
      game: game,
      user: white,
      ply: 1,
      uci: "e2e4",
      fen_after: "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1"
    )

    fork_request = ForkRequest.create!(
      source_game: game,
      source_move_record: move_record,
      requester: white,
      opponent: black,
      source_fen: move_record.fen_after,
      status: :pending
    )

    allow(Turbo::StreamsChannel).to receive(:broadcast_replace_to)

    sign_in_as(black)

    expect {
      post accept_game_fork_request_path(game, fork_request), headers: turbo_stream_headers
    }.to change { Game.count }.by(1)

    fork_request.reload
    expect(fork_request).to be_accepted
    expect(fork_request.forked_game).to be_present

    forked_game = fork_request.forked_game
    expect(forked_game.fen).to eq(move_record.fen_after)
    expect(forked_game).to be_multiplayer
    expect(forked_game.white_user_id).to eq(white.id)
    expect(forked_game.black_user_id).to eq(black.id)

    # Broadcast redirect to requester (white)
    expect(Turbo::StreamsChannel).to have_received(:broadcast_replace_to).with(
      white,
      hash_including(target: "modal")
    )

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("data-controller=\"turbo-visit\"")
    expect(response.body).to include(game_path(forked_game))
  end

  it "declines a fork request, closes the modal for opponent, and notifies the requester" do
    white = User.create!(email: "fork_white_decline@example.com", password: "password", password_confirmation: "password")
    black = User.create!(email: "fork_black_decline@example.com", password: "password", password_confirmation: "password")

    game = Game.create!(white_user: white, black_user: black)
    move_record = MoveRecord.create!(
      game: game,
      user: white,
      ply: 1,
      uci: "e2e4",
      fen_after: "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1"
    )

    fork_request = ForkRequest.create!(
      source_game: game,
      source_move_record: move_record,
      requester: white,
      opponent: black,
      source_fen: move_record.fen_after,
      status: :pending
    )

    allow(Turbo::StreamsChannel).to receive(:broadcast_replace_to)

    sign_in_as(black)

    post decline_game_fork_request_path(game, fork_request), headers: turbo_stream_headers

    fork_request.reload
    expect(fork_request).to be_declined

    expect(Turbo::StreamsChannel).to have_received(:broadcast_replace_to).with(
      white,
      hash_including(target: "modal")
    )

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("action=\"update\"")
    expect(response.body).to include("target=\"modal\"")
  end
end
