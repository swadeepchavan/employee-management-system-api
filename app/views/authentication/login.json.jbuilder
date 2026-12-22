json.message "Login successful"
json.token @token

json.user do
  json.partial! "users/user", user: @employee
end
