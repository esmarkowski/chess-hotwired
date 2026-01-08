require "rails_helper"

RSpec.describe Games::BroadcastGameUpdateJob, type: :job do
  it "broadcasts board and moves replacements" do
    game = Game.create!(
      fen: Game::START_FEN,
      white_user: User.create!(email: "white_job@example.com", password: "password", password_confirmation: "password")
    )

    allow(Turbo::StreamsChannel).to receive(:broadcast_replace_to)

    described_class.perform_now(game.id)

    # Broadcasts: turn indicator, board (fallback when no move_uci), moves list
    expect(Turbo::StreamsChannel).to have_received(:broadcast_replace_to).exactly(3).times
  end
end
