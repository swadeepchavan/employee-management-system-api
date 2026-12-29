class Api::V1::LeaveRequestsController < ApplicationController
  include Authentication
  include Api::V1::ErrorHandler

  # Get all leave request
  def index
    if current_user.hr?
      @leave_requests = LeaveRequest.all
    else
      @leave_requests = current_user.leave_requests
    end

    Rails.logger.info "CURRENT USER: #{current_user.id}"
    Rails.logger.info "LEAVE REQUESTS: #{@leave_requests.count}"

    render :index, formats: [:json], status: :ok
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
