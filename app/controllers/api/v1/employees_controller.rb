class Api::V1::EmployeesController < ApplicationController
  include Api::V1::ErrorHandler # Error handling concern for employee-related actions
  # fetchng all employees
  def index
    @employees = fetch_employees
  end

  # fetch employee by id
  def show
    @employee = Employee.find_by(id: params[:id])

    if @employee
      render :show, status: :ok
    else
      render_error "Employee not found", :not_found
    end
  end

  # create an employee
  def create
    employee = Employee.new(employee_params)
    employee.save

    if employee.persisted?
      render json: {
        id: employee.id,
        employee_code: employee.employee_code,
        name: "#{employee.first_name} #{employee.last_name}",
        designation: employee.designation,
        joining_date: employee.joining_date,
        employment_status: employee.employment_status,
        message: "Employee created successfully"
      }, status: :created
    else
      render json: {
        message: "Employee creation failed",
        errors: employee.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # update an employee
  def update
    @employee = Employee.find_by(id: params[:id])

    if @employee
      if @employee.update(employee_params)
        render :update, status: :ok
      else
        render_error "Employee update failed", :unprocessable_entity, @employee.errors.full_messages
      end
    else
      render_error "Employee not found", :not_found
    end
  end

  # deactivate an employee
  def deactivate
  @employee = Employee.find_by(id: params[:id])

  if @employee
    if @employee.employment_status == "inactive"
      render_error "Employee is already inactive", :unprocessable_entity

    elsif @employee.update(employment_status: "inactive")
      render :deactivate, status: :ok
    else
      render_error "Employee deactivation failed", :unprocessable_entity, @employee.errors.full_messages
    end

  else
      render_error "Employee not found", :not_found
  end
  end

  # activate an employee
  def activate
  @employee = Employee.find_by(id: params[:id])

  if @employee
    if @employee.employment_status == "active"
      render_error "Employee already active", :unprocessable_entity

    elsif @employee.update(employment_status: "active")
      render :activate, status: :ok

    else
      render_error "Employee activation failed", :unprocessable_entity, @employee.errors.full_messages
    end

  else
    render_error "Employee not found", :not_found
  end
  end

  private
  def employee_params
    params.require(:employee).permit(
    :first_name,
    :last_name,
    :phone,
    :designation,
    :joining_date,
    :manager_id
    )
  end
  # fetching employees
  def fetch_employees
    Employee.all
  end
end
