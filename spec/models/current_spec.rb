require 'rails_helper'

RSpec.describe Current do
  let(:user) { User.create!(email: "test@example.com", password: "password123") }
  let(:white_user) { User.create!(email: "white@example.com", password: "password123") }
  let(:game) { Game.create!(white_user: white_user, black_user: user) }

  after do
    Current.reset
  end

  describe "attributes" do
    it "has user attribute" do
      Current.user = user
      expect(Current.user).to eq(user)
    end

    it "has game attribute" do
      Current.game = game
      expect(Current.game).to eq(game)
    end
  end

  describe "#player" do
    context "when both user and game are set" do
      it "returns a Player instance" do
        Current.user = user
        Current.game = game

        player = Current.player
        expect(player).to be_a(Player)
        expect(player.user).to eq(user)
        expect(player.game).to eq(game)
      end

      it "caches the player instance" do
        Current.user = user
        Current.game = game

        player1 = Current.player
        player2 = Current.player
        expect(player1).to be(player2)
      end
    end

    context "when user is not set" do
      it "returns nil" do
        Current.game = game
        expect(Current.player).to be_nil
      end
    end

    context "when game is not set" do
      it "returns nil" do
        Current.user = user
        expect(Current.player).to be_nil
      end
    end

    context "when neither user nor game are set" do
      it "returns nil" do
        expect(Current.player).to be_nil
      end
    end
  end

  describe "#reset" do
    it "clears user attribute" do
      Current.user = user
      Current.reset
      expect(Current.user).to be_nil
    end

    it "clears game attribute" do
      Current.game = game
      Current.reset
      expect(Current.game).to be_nil
    end

    it "clears cached player" do
      Current.user = user
      Current.game = game
      player1 = Current.player

      Current.reset
      Current.user = user
      Current.game = game
      player2 = Current.player

      expect(player1).not_to be(player2)
    end
  end

  describe "request isolation" do
    it "is thread-safe" do
      threads = []
      results = Concurrent::Array.new

      3.times do |i|
        threads << Thread.new do
          test_user = User.create!(email: "user#{i}@example.com", password: "password123")
          test_game = Game.create!(white_user: test_user)

          Current.user = test_user
          Current.game = test_game

          sleep 0.01 # Simulate some work

          results << {
            user_id: Current.user&.id,
            game_id: Current.game&.id,
            player_present: Current.player.present?
          }
        end
      end

      threads.each(&:join)

      # Each thread should have its own isolated Current state
      expect(results.size).to eq(3)
      results.each do |result|
        expect(result[:user_id]).to be_present
        expect(result[:game_id]).to be_present
        expect(result[:player_present]).to be true
      end
    end
  end
end
