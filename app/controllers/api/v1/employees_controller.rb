class Api::V1::EmployeesController < ApplicationController
  # fetchng all employees
  def index
    @employees = Employee.all
  end

  # fetch employee by id
  def show
    @employee = Employee.find_by(id: params[:id])

    if @employee
      render :show, status: :ok
    else
      render json: {
        message: "Employee not found"
      }, status: :not_found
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
      if employee.update(employee_params)
        render :update, status: :ok
      else
        render json: {
          message: "Employee update failed",
          errors: @employee.errors.full_messages
        }, status: :unprocessable_entity
      end
    else
      render json: {
        message: "Employee not found"
      }, status: :not_found
    end
  end

  # deactivate an employee
  def deactivate
  @employee = Employee.find_by(id: params[:id])

  if @employee
    if @employee.employment_status == "inactive"
      render json: {
        message: "Employee is already inactive"
      }, status: :unprocessable_entity

    elsif @employee.update(employment_status: "inactive")
      render :deactivate, status: :ok
    else
      render json: {
        message: "Employee deactivation failed",
        errors: @employee.errors.full_messages
      }, status: :unprocessable_entity
    end

    else
    render json: {
      message: "Employee not found"
    }, status: :not_found
    end
  end

  # activate an employee
  def activate
  @employee = Employee.find_by(id: params[:id])

  if @employee
    if @employee.employment_status == "active"
      render json: {
        message: "Employee is already active"
      }, status: :unprocessable_entity

    elsif @employee.update(employment_status: "active")
      render :activate, status: :ok

    else
      render json: {
        message: "Employee activation failed",
        errors: @employee.errors.full_messages
      }, status: :unprocessable_entity
    end

  else
    render json: {
      message: "Employee not found"
    }, status: :not_found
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
end
