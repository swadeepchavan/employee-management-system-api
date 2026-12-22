json.message "User created successfully"

json.user do
  json.partial! "users/user", user: @user

  if @user.employee.present?
    json.employee do
      json.extract! @user.employee,
                    :id,
                    :employee_code,
                    :first_name,
                    :last_name,
                    :designation,
                    :joining_date,
                    :employment_status
    end
  end
end
