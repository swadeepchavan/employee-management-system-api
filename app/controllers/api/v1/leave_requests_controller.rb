class Api::V1::LeaveRequestsController < ApplicationController
  include Authentication
  include Api::V1::ErrorHandler

  # Get all leave request
  def index
    if current_user.hr?
      @leave_requests = LeaveRequest.all
    elsif current_user.employee?
      @leave_requests = current_user.leave_requests
    else
      return render_error("You are not authorized to access leave request", :forbidden)
    end

    render :index, formats: [ :json ], status: :ok
  end
  # Create leave request
  def create
    @leave_request = current_user.leave_requests.new(leave_request_params)

    if @leave_request.save
      render :create, formats: [ :json ], status: :created

    else
      render_error(@leave_request.errors.full_messages, :unprocessable_entity)
    end
  end

  # Get specific leave request with rbac (like employee can see his own request only and hr can see the leave request of any employee with id)
  def show
    unless current_user.hr? || current_user.employee?
      return render_error("You are not authorized", :forbidden)
    end

    @leave_request = LeaveRequest.find_by(id: params[:id])

    return render_error("Leave request not found", :not_found) unless @leave_request

    if current_user.employee? && @leave_request.employee_id != current_user.id
      return render_error("Not authorized", :forbidden)
    end

    render :show, formats: [ :json ], status: :ok
  end

  # Approve leave request
  def approve
    unless current_user.hr?
      return render_error("You are not authorized", :forbidden)
    end

    @leave_request = LeaveRequest.find_by(id: params[:id])

    unless @leave_request
      return render_error("Leave request not found", :not_found)
    end

    unless @leave_request.status == "pending"
      return render_error(
        "Can't approve leave that is already approved or rejected",
        :unprocessable_entity
      )
    end

    if @leave_request.update(
      status: "approved",
      reviewed_by: current_user
    )
    render :approve, formats: [ :json ], status: :ok
    else
      render_error(@leave_request.errors.full_messages, :unprocessable_entity)
    end
  end

  private
  def leave_request_params
    params.require(:leave_request).permit(
      :start_date,
      :end_date,
      :leave_type,
      :reason
    )
  end
end
