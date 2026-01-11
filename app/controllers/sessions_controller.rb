class SessionsController < ApplicationController
  layout "auth"

  before_action :redirect_if_authenticated, only: [ :new, :create ]

  def new
  end

  def create
    user = User.find_by(email: params.dig(:session, :email).to_s.strip.downcase)

    if user&.authenticate(params.dig(:session, :password))
      session[:user_id] = user.id
      redirect_to redirect_path_after_sign_in, notice: "Signed in"
    else
      flash.now[:alert] = "Invalid email or password"
      render :new, status: :unprocessable_content
    end
  end

  def destroy
    reset_session
    redirect_to sign_in_path, notice: "Signed out"
  end

  private

  def redirect_if_authenticated
    redirect_to root_path if logged_in?
  end

  def redirect_path_after_sign_in
    return_to = session.delete(:return_to)
    return_to || root_path
  end
end
