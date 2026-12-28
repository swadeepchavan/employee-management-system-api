json.message "Department created successfully"

json.department do
  json.partial! "api/v1/departments/department", department: @department
end
