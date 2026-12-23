json.message "Employee created successfully"

json.employee do
  json.partial! "api/v1/employees/employee",
                 employee: @employee
end
