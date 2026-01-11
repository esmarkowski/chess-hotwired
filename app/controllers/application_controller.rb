class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  include Pagy::Method
  include CurrentHelpers

  before_action :set_current_user

  helper_method :current_user, :logged_in?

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

  def set_current_user
    Current.user = current_user
  end
end
