# frozen_string_literal: true

# Provides helper methods for accessing Current attributes in controllers and views
module CurrentHelpers
  extend ActiveSupport::Concern

  included do
    helper_method :current_game, :current_player
  end

  # Helper method to access current game in views
  def current_game
    Current.game
  end

  # Helper method to access current player in views
  def current_player
    Current.player
  end
end
