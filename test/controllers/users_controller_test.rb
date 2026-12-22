require "test_helper"

class UsersControllerTest < ActionDispatch::IntegrationTest
  test "admin can create an allowed role but not another admin" do
    admin = Employee.create!(
      email: "admin@example.com",
      password: "password123",
      role: "admin",
      first_name: "Avery",
      last_name: "Admin",
      designation: "Administrator",
      joining_date: Date.current
    )

    assert_difference("Employee.count", 1) do
      create_employee(admin, "hr")
    end

    assert_response :created
    assert_equal "hr", response.parsed_body.dig("user", "role")

    assert_no_difference("Employee.count") do
      create_employee(admin, "admin")
    end

    assert_response :forbidden
  end

  private

  def create_employee(admin, role)
    post "/users",
      params: {
        employee: {
          email: "new-#{role}@example.com",
          password: "password123",
          role: role,
          first_name: "New",
          last_name: "Employee",
          designation: "Developer",
          joining_date: Date.current
        }
      },
      headers: { "Authorization" => "Bearer #{JsonWebToken.encode(admin.id)}" },
      as: :json
  end
end
