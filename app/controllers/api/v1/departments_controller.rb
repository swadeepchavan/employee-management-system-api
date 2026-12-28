class Api::V1::DepartmentsController < ApplicationController
  before_action :authorize_department_management, only: [ :create, :update, :activate, :deactivate, :employees ]
  before_action :set_department, only: [ :show, :update, :activate, :deactivate, :employees ]

  def index
    @departments = Department.order(:name)

    render :index, formats: [ :json ], status: :ok
  end

  def show
    @message = "Department fetched successfully"

    render :show, formats: [ :json ], status: :ok
  end

  def create
    @department = Department.new(department_params)

    if @department.save
      render :create, formats: [ :json ], status: :created
    else
      render json: {
        errors: @department.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def update
    if @department.update(department_params)
      @message = "Department updated successfully"

      render :show, formats: [ :json ], status: :ok
    else
      render json: { errors: @department.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def deactivate
    update_department_status(false)
  end

  def activate
    update_department_status(true)
  end

  def employees
    @employees = @department.employees.order(:first_name)

    render :employees, formats: [ :json ], status: :ok
  end

  private

  def authorize_department_management
    authorize_role("admin", "hr")
  end

  def set_department
    @department = Department.find_by(id: params[:id])

    unless @department
      render json: {
        message: "Department not found"
      }, status: :not_found
    end
  end

  def department_params
    params.require(:department).permit(:name, :description)
  end

  def update_department_status(status)
    if @department.active == status
      return render json: { message: "Department is already #{status ? 'active' : 'inactive'}" }, status: :unprocessable_entity
    end

    if @department.update(active: status)
      @message = status ? "Department activated successfully" : "Department deactivated successfully"

      render :show, formats: [ :json ], status: :ok
    else
      render json: { errors: @department.errors.full_messages }, status: :unprocessable_entity
    end
  end
end
