
class Api::V1::EmployeesController < ApplicationController
  include Api::V1::ErrorHandler

  ALLOWED_ROLES = {
    "admin" => %w[hr manager employee],
    "hr" => %w[hr manager employee]
  }.freeze

  before_action :authorize_employee_management
  before_action :set_employee, only: [ :show, :update, :activate, :deactivate, :assign_department ]

  # Fetch all employees
  def index
    @employees = fetch_employees
  end

  # Fetch an employee
  def show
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
      render_error(
        "Employee creation failed",
        :unprocessable_entity,
        @employee.errors.full_messages
      )
    end
  end

  # Update an employee
  def update
    return forbidden if @employee.admin? && !current_user.admin?

    if @employee.update(update_employee_params)
      render :update, formats: [ :json ], status: :ok
    else
      render_error(
        "Employee update failed",
        :unprocessable_entity,
        @employee.errors.full_messages
      )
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

  def assign_department
    return forbidden if @employee.admin? && !current_user.admin?

    department = Department.find_by(
      id: params.require(:department_id)
    )

    unless department
      return render json: {
        message: "Department not found"
      }, status: :not_found
    end

    unless department.active?
      return render json: {
        message: "Cannot assign employee to an inactive department"
      }, status: :unprocessable_entity
    end

    if @employee.department_id == department.id
      return render json: {
        message: "Employee already belongs to this department"
      }, status: :unprocessable_entity
    end

    if @employee.update(department: department)
      @message = "Department assigned successfully"

      render :show, formats: [ :json ], status: :ok
    else
      render json: {
        errors: @employee.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  private

  # Authorize employee management
  def authorize_employee_management
    authorize_role("admin", "hr")
  end

  # Fetch employee by ID
  def set_employee
    @employee = Employee.find_by(id: params[:id])

    unless @employee
      render_error("Employee not found", :not_found)
    end
  end

  # Permitted parameters for creating an employee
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

  # Permitted parameters for updating an employee
  def update_employee_params
    params.require(:employee).permit(
      :first_name,
      :last_name,
      :phone,
      :designation,
      :joining_date,
      :manager_id
    )
  end

  # Update employee employment status
  def update_employment_status(status)
    if @employee.employment_status == status
      return render_error(
        "Employee is already #{status}",
        :unprocessable_entity
      )
    end

    if @employee.update(employment_status: status)
      if status == "active"
        render :activate, formats: [ :json ], status: :ok
      else
        render :deactivate, formats: [ :json ], status: :ok
      end
    else
      render_error(
        "Employee status update failed",
        :unprocessable_entity,
        @employee.errors.full_messages
      )
    end
  end

  # Fetch all employees
  def fetch_employees
    Employee.all
  end
end
