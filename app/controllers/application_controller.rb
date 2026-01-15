class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  include Pagy::Method
  include CurrentHelpers

  before_action :set_current_user

  helper_method :current_user, :logged_in?
  helper_method :ui_preference, :ui_preferences, :ui_viewer_side

  UI_PREFERENCE_DEFAULTS = {
    moves: false,
    coordinates: false,
    flip_board: false
  }.freeze

  UI_PREFERENCE_SESSION_KEYS = {
    moves: :ui_moves,
    coordinates: :ui_coordinates,
    flip_board: :ui_flip_board
  }.freeze

  def current_user
    return @current_user if defined?(@current_user)

    @current_user = User.find_by(id: session[:user_id])
  end

  def logged_in?
    current_user.present?
  end

  def require_login!
    return if logged_in?

    session[:return_to] = request.fullpath if request.get? || request.head?
    redirect_to sign_in_path, alert: "Please sign in"
  end

  private

  def ui_preference_key(name)
    case name.to_sym
    when :moves_view
      :moves
    when :coordinates_view
      :coordinates
    else
      name.to_sym
    end
  end

  def ui_preference(name)
    key = ui_preference_key(name)
    session_key = UI_PREFERENCE_SESSION_KEYS.fetch(key)
    default = UI_PREFERENCE_DEFAULTS.fetch(key)

    value = session[session_key]
    return default if value.nil?
    return value if value == true || value == false

    default
  end

  def ui_preferences
    {
      moves_view: ui_preference(:moves_view),
      coordinates_view: ui_preference(:coordinates_view),
      flip_board: ui_preference(:flip_board)
    }
  end

  def ui_viewer_side(viewer_side)
    side = viewer_side.presence || "white"
    side
  end

  def set_current_user
    Current.user = current_user
  end
end
