class UsersController < ApplicationController
  ALLOWED_ROLES = {
    "admin" => %w[hr manager employee],
    "hr" => %w[hr manager employee]
     }.freeze

  before_action :authorize_user_creation, only: :create

 def create
  attributes = user_params
  requested_role = attributes.fetch(:role, "employee")

  unless ALLOWED_ROLES.fetch(current_user.role, []).include?(requested_role)
    return forbidden
  end

  @user = User.new(attributes)


  # if the requested role is employee, manager or hr, then we will create an employee record for the user
  if %w[employee manager hr].include?(requested_role)
    # if employee params are not provided, then we will return an error
    if params[:employee].blank?
    return render json: {
      message: "Employee details are required for creating a user with role #{requested_role}"
    }, status: :unprocessable_entity
    end

    @user.build_employee(employee_params)
  end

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

  def employee_params
    params.require(:employee).permit(:first_name, :last_name, :designation, :joining_date, :manager_id)
  end
end