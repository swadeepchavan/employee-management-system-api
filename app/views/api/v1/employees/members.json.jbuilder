json.manager do
  json.id @manager.id
  json.first_name @manager.first_name
  json.last_name @manager.last_name
end

json.team_members @members do |member|
  json.partial! "api/v1/employees/employee", employee: member
end
