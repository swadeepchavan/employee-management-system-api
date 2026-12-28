json.message "Leave requests fetched successfully"

json.leave_requests do
  json.array! @leave_requests do |leave_request|
    json.partial! "api/v1/leave_requests/leave_request",
                  leave_request: leave_request
  end
end