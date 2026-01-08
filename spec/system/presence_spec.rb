require 'rails_helper'

RSpec.describe 'Presence indicator', type: :system, js: true do
  let(:white_user) { User.create!(email: 'white@example.com', password: 'password') }
  let(:black_user) { User.create!(email: 'black@example.com', password: 'password') }
  let(:game) { Game.create!(white_user: white_user, black_user: black_user) }

  before do
    driven_by(:selenium_chrome_headless)
  end

  it 'shows gray pulsing indicator when opponent is offline' do
    sign_in_as(white_user)
    visit game_path(game)

    indicator = find('[data-presence-target="indicator"]')
    expect(indicator[:class]).to include('text-slate-400')
    expect(indicator[:class]).to include('fa-fade')
  end

  it 'shows green indicator when opponent is online', skip: 'Requires real ActionCable connection' do
    # This would require a more complex setup with multiple browser sessions
    # to properly test presence across connections
  end

  def sign_in_as(user)
    visit sign_in_path
    fill_in 'Email', with: user.email
    fill_in 'Password', with: 'password'
    click_button 'Sign in'
  end
end
