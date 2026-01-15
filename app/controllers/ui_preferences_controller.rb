class UiPreferencesController < ApplicationController
  before_action :require_login!

  def update
    updates = extract_updates

    if updates.key?(:invalid)
      render json: { error: "invalid value", invalid: updates.fetch(:invalid) }, status: :unprocessable_entity
      return
    end

    updates.each do |name, value|
      session_key = UI_PREFERENCE_SESSION_KEYS.fetch(name)
      session[session_key] = value
    end

    render json: { ok: true, preferences: ui_preferences }, status: :ok
  end

  private

  def extract_updates
    raw = params[:ui_preferences]
    raw = params if raw.blank?

    permitted = ActionController::Parameters
      .new(raw.to_unsafe_h)
      .permit(:moves, :coordinates, :moves_view, :coordinates_view, :flip_board)

    invalid = []
    updates = {}

    key_map = {
      moves: :moves,
      moves_view: :moves,
      coordinates: :coordinates,
      coordinates_view: :coordinates,
      flip_board: :flip_board
    }

    key_map.each do |incoming, canonical|
      next unless permitted.key?(incoming)

      parsed = parse_boolean(permitted[incoming])
      if parsed.nil?
        invalid << incoming
      else
        updates[canonical] = parsed
      end
    end

    return { invalid: invalid } if invalid.any?

    updates
  end

  def parse_boolean(value)
    return true if value == true
    return false if value == false

    return true if value == 1 || value == "1"
    return false if value == 0 || value == "0"

    return nil unless value.is_a?(String)

    normalized = value.strip.downcase
    return true if normalized == "true"
    return false if normalized == "false"

    nil
  end
end
