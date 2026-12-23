json.message "Login successful"
json.token @token

json.employee do
  json.partial! "api/v1/employees/employee", employee: @employee
end
