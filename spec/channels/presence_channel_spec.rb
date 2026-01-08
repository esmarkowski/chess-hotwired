require 'rails_helper'

RSpec.describe PresenceChannel, type: :channel do
  let(:user) { User.create!(email: 'test@example.com', password: 'password') }
  let(:game) { Game.create!(white_user: user) }

  before do
    stub_connection current_user: user
  end

  it 'subscribes to the presence channel' do
    subscribe(game_id: game.id)
    expect(subscription).to be_confirmed
  end

  it 'broadcasts presence when user appears' do
    subscribe(game_id: game.id)

    expect {
      perform :appear, user_id: user.id
    }.to have_broadcasted_to(PresenceChannel.broadcasting_for("game_#{game.id}")).with(
      hash_including(user_ids: [ user.id ])
    )
  end

  it 'removes user from presence on unsubscribe' do
    subscribe(game_id: game.id)
    perform :appear, user_id: user.id

    unsubscribe

    redis_key = "game:#{game.id}:presence"
    expect(REDIS.smembers(redis_key)).not_to include(user.id.to_s)
  end
end
