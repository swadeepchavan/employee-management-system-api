json.message "Department fetched successfully"

json.departments @departments do |department|
  json.partial! "api/v1/departments/department", department: department
end
