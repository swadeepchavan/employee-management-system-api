class AuthenticationController < ApplicationController
  skip_before_action :authenticate_user, only: :login

  def login
    @user = User.authenticate_by(email: params[:email], password: params[:password])

    if @user 
      @token = JsonWebToken.encode(@user.id)

      render :login, formats: [:json], status: :ok
    else
      render json: { error: "Invalid email or password" }, status: :unauthorized
    end
  end

  def me
    @user = current_user
    render :me, formats: [:json], status: :ok
  end
end
