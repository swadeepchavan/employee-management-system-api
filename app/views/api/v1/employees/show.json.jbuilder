json.message @message

json.employee do
  json.partial! "api/v1/employees/employee",
                employee: @employee
end
