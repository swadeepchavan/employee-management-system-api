json.message "Leave request approved successfully"

json.leave_request do
  json.partial! "api/v1/leave_requests/leave_request",
                leave_request: @leave_request
end
