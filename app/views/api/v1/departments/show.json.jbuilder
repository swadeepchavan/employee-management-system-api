json.message @message

json.department do
  json.partial! "api/v1/departments/department", department: @department
end
