json.message "Employee created successfully"

json.user do
  json.partial! "users/user", user: @employee
  json.employee do
    json.extract! @employee,
                  :id,
                  :first_name,
                  :last_name,
                  :designation,
                  :joining_date,
                  :employment_status
  end
end
