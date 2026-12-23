class Api::V1::EmployeesController < ApplicationController
  ALLOWED_ROLES = {
    "admin" => %w[hr manager employee],
    "hr" => %w[hr manager employee]
  }.freeze

  before_action :authorize_employee_management
  before_action :set_employee, only: [ :show, :update, :activate, :deactivate ]

  # Fetch all employees
  def index
    @employees = Employee.all

    render :index, formats: [ :json ], status: :ok
  end

  # Fetch an employee
  def show
    @message = "Employee fetched successfully"

    render :show, formats: [ :json ], status: :ok
  end

  # Create an employee
  def create
    requested_role = params.require(:employee).fetch(:role, "employee")
    requested_role = "employee" if requested_role.blank?

    unless requested_role.is_a?(String) &&
        ALLOWED_ROLES.fetch(current_user.role, []).include?(requested_role)
      return forbidden
    end

    @employee = Employee.new(create_employee_params)
    @employee.role = requested_role

    if @employee.save
      render :create, formats: [ :json ], status: :created
    else
      render json: {
        errors: @employee.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # Update an employee
  def update
    return forbidden if @employee.admin? && !current_user.admin?

    if @employee.update(update_employee_params)
      @message = "Employee updated successfully"

      render :show, formats: [ :json ], status: :ok
    else
      render json: {
        errors: @employee.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # Deactivate an employee
  def deactivate
    return forbidden if @employee.admin?

    update_employment_status("inactive")
  end

  # Activate an employee
  def activate
    return forbidden if @employee.admin? && !current_user.admin?

    update_employment_status("active")
  end

  private

  def authorize_employee_management
    authorize_role("admin", "hr")
  end

  def set_employee
    @employee = Employee.find_by(id: params[:id])

    unless @employee
      render json: {
        message: "Employee not found"
      }, status: :not_found
    end
  end

  def create_employee_params
    params.require(:employee).permit(
      :email,
      :password,
      :first_name,
      :last_name,
      :phone,
      :designation,
      :joining_date,
      :manager_id
    )
  end

  def update_employee_params
    params.require(:employee).permit(
      :first_name,
      :last_name,
      :phone,
      :designation,
      :joining_date
    )
  end

  def update_employment_status(status)
    if @employee.employment_status == status
      return render json: {
        message: "Employee is already #{status}"
      }, status: :unprocessable_entity
    end

    if @employee.update(employment_status: status)
      @message = if status == "active"
                   "Employee activated successfully"
      else
                   "Employee deactivated successfully"
      end

      render :show, formats: [ :json ], status: :ok
    else
      render json: {
        errors: @employee.errors.full_messages
      }, status: :unprocessable_entity
    end
  end
end
