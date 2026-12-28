json.message "Department employees fetched successfully"

json.department do
  json.partial! "api/v1/departments/department", department: @department
end

json.total_employees @employees.size

json.employees @employees do |employee|
  json.partial! "api/v1/employees/employee", employee: employee
end
