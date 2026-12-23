json.employees @employees do |employee|
  json.partial! "api/v1/employees/employee", employee: employee
end

json.message "Employees fetched successfully"
