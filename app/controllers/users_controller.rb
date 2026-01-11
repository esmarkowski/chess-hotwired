class UsersController < ApplicationController
  layout "auth"

  before_action :redirect_if_authenticated, only: [ :new, :create ]

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)

    if @user.save
      session[:user_id] = @user.id
      redirect_to redirect_path_after_sign_up, notice: "Welcome!"
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  def redirect_if_authenticated
    redirect_to root_path if logged_in?
  end

  def redirect_path_after_sign_up
    return_to = session.delete(:return_to)
    return_to || root_path
  end

  def user_params
    params.require(:user).permit(:email, :password, :password_confirmation)
  end
end
