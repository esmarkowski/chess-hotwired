require 'rails_helper'

RSpec.describe ApplicationHelper, type: :helper do
  let(:user) { User.create!(email: 'test@example.com', password: 'password') }
  let(:other_user) { User.create!(email: 'other@example.com', password: 'password') }
  let(:game) { Game.create!(white_user: user, black_user: other_user) }

  before do
    allow(helper).to receive(:current_user).and_return(user)
  end

  describe '#current_player_white?' do
    it 'returns true when current user is white player' do
      expect(helper.current_player_white?(game)).to be true
    end

    it 'returns false when current user is not white player' do
      allow(helper).to receive(:current_user).and_return(other_user)
      expect(helper.current_player_white?(game)).to be false
    end

    it 'returns false when not logged in' do
      allow(helper).to receive(:current_user).and_return(nil)
      expect(helper.current_player_white?(game)).to be false
    end
  end

  describe '#current_player_black?' do
    it 'returns true when current user is black player' do
      allow(helper).to receive(:current_user).and_return(other_user)
      expect(helper.current_player_black?(game)).to be true
    end

    it 'returns false when current user is not black player' do
      expect(helper.current_player_black?(game)).to be false
    end

    it 'returns false when not logged in' do
      allow(helper).to receive(:current_user).and_return(nil)
      expect(helper.current_player_black?(game)).to be false
    end
  end
end
