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

  it 'can perform appear action' do
    subscribe(game_id: game.id)
    expect { perform :appear, user_id: user.id }.not_to raise_error
  end

  it 'can unsubscribe without errors' do
    subscribe(game_id: game.id)
    expect { unsubscribe }.not_to raise_error
  end
end
