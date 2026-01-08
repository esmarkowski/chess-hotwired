require 'rails_helper'

RSpec.describe ApplicationHelper, type: :helper do
  let(:user) { User.create!(email: 'test@example.com', password: 'password') }
  let(:other_user) { User.create!(email: 'other@example.com', password: 'password') }
  let(:game) { Game.create!(white_user: user, black_user: other_user) }

  before do
    Current.user = user
    Current.game = game
  end

  after do
    Current.reset
  end

  describe '#turn_text' do
    let(:position) { Chess::Position.from_fen(game.fen) }

    context 'when current player is to move' do
      it 'returns "Your turn"' do
        expect(helper.turn_text(game, position)).to eq("Your turn")
      end
    end

    context 'when current player is not to move' do
      before do
        game.update!(fen: "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1")
      end

      it 'returns the side to move' do
        position = Chess::Position.from_fen(game.fen)
        expect(helper.turn_text(game, position)).to eq("Black's turn")
      end
    end

    context 'when in a solo game' do
      let(:solo_game) { Game.create!(white_user: user, black_user: user, mode: "solo") }

      before do
        Current.game = solo_game
      end

      it 'returns the side to move, not "Your turn"' do
        position = Chess::Position.from_fen(solo_game.fen)
        expect(helper.turn_text(solo_game, position)).to eq("White's turn")
      end

      it 'shows Black\'s turn after white moves' do
        solo_game.update!(fen: "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1")
        position = Chess::Position.from_fen(solo_game.fen)
        expect(helper.turn_text(solo_game, position)).to eq("Black's turn")
      end
    end

    context 'when not logged in' do
      before do
        Current.user = nil
      end

      it 'returns the side to move' do
        expect(helper.turn_text(game, position)).to eq("White's turn")
      end
    end
  end
end
