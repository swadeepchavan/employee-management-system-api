class UsersController < ApplicationController
  ALLOWED_ROLES = {
    "admin" => %w[hr manager employee],
    "hr" => %w[hr manager employee]
  }.freeze

  before_action :authorize_user_creation, only: :create

  def create
    attributes = employee_params
    requested_role = attributes[:role].presence || "employee"

    unless ALLOWED_ROLES.fetch(current_user.role, []).include?(requested_role)
      return forbidden
    end

    @employee = Employee.new(attributes)

    if @employee.save
      render :create, formats: [ :json ], status: :created
    else
      render json: {
        errors: @employee.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  private

  def authorize_user_creation
    authorize_role("admin", "hr")
  end

  def employee_params
    params.require(:employee).permit(
      :email,
      :password,
      :role,
      :first_name,
      :last_name,
      :phone,
      :designation,
      :joining_date,
      :manager_id
    )
  end
end
