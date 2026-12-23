json.employee do
  json.partial! "api/v1/employees/employee", employee: @employee
end

json.message "Employee deactivated successfully"
