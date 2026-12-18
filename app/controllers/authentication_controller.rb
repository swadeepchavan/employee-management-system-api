class AuthenticationController < ApplicationController
  def login
    user = User.authenticate_by(
      email: params[:email],
      password: params[:password]
    )

    if user
      token = JsonWebToken.encode(user.id)

      render json: {
        message: "Login successful",
        token: token,
        user: {
          id: user.id,
          email: user.email,
          role: user.role
          }
      }, status: :ok
    else
      render json: {
        error: "Invalid email or password"
      }, status: :unauthorized  
    end
  end
end
