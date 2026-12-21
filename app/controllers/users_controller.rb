class UsersController < ApplicationController
  ALLOWED_ROLES = {
    "admin" => %w[hr manager employee],
    "hr" => %w[hr manager employee]
     }.freeze

  before_action :authorize_user_creation, only: :create

  def create
    attributes = user_params
    requested_role = attributes.fetch(:role,"employee")

    unless ALLOWED_ROLES.fetch(current_user.role, []).include?(requested_role)
      return forbidden
    end

    @user = User.new(attributes)
    @user.role = requested_role

    if @user.save
      render :create, formats: [:json], status: :created
    else
      render json: { errors: @user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private 

  def authorize_user_creation
    authorize_role("admin", "hr")
  end

  def user_params
    params.require(:user).permit(:email, :password, :role)
  end
end


