def build_hierarchy(employee)
  {
    id: employee.id,
    name: "#{employee.first_name} #{employee.last_name}",
    role: employee.role,
    designation: employee.designation,
    team_members: employee.team_members.map do |member|
      build_hierarchy(member)
    end
  }
end

json.hierarchy build_hierarchy(@admin)
