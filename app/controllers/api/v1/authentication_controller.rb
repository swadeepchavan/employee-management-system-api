class Api::V1::AuthenticationController < ApplicationController
  skip_before_action :authenticate_user, only: :login

  def login
    @employee = Employee.authenticate_by(
      email: params[:email],
      password: params[:password]
    )

    if @employee
      unless @employee.employment_status == "active"
        return render json: {
          error: "Your account is inactive"
        }, status: :forbidden
      end

      @token = JsonWebToken.encode(@employee.id)

      render :login, formats: [ :json ], status: :ok
    else
      render json: {
        error: "Invalid email or password"
      }, status: :unauthorized
    end
  end

  def me
    @employee = current_user
    render :me, formats: [ :json ], status: :ok
  end
end
