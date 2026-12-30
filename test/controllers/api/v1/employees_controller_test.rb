require "test_helper"

class Api::V1::EmployeesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = create_employee("admin")
    @hr = create_employee("hr")
    @manager = create_employee("manager")
    @employee = create_employee("employee")
  end

  test "admin can create HR" do
    assert_difference("Employee.count", 1) do
      register_employee(@admin, "hr")
    end

    assert_response :created
    assert_equal "hr", response.parsed_body.dig("employee", "role")
  end

  test "HR can create manager" do
    assert_difference("Employee.count", 1) do
      register_employee(@hr, "manager")
    end

    assert_response :created
  end

  test "HR can create another HR" do
    assert_difference("Employee.count", 1) do
      register_employee(@hr, "hr")
    end

    assert_response :created
  end

  test "HR can create employee" do
    assert_difference("Employee.count", 1) do
      register_employee(@hr, "employee")
    end

    assert_response :created
  end

  test "admin cannot create another admin" do
    assert_no_difference("Employee.count") do
      register_employee(@admin, "admin")
    end

    assert_response :forbidden
  end

  test "HR cannot create admin" do
    assert_no_difference("Employee.count") do
      register_employee(@hr, "admin")
    end

    assert_response :forbidden
  end

  test "manager cannot create employee" do
    assert_no_difference("Employee.count") do
      register_employee(@manager, "employee")
    end

    assert_response :forbidden
  end

  test "employee cannot create another employee" do
    assert_no_difference("Employee.count") do
      register_employee(@employee, "employee")
    end

    assert_response :forbidden
  end

  test "registration without token returns unauthorized" do
    assert_no_difference("Employee.count") do
      post "/api/v1/employees",
        params: { employee: valid_attributes },
        as: :json
    end

    assert_response :unauthorized
  end

  test "invalid employee details are rejected" do
    assert_no_difference("Employee.count") do
      post "/api/v1/employees",
        params: {
          employee: valid_attributes.merge(first_name: nil)
        },
        headers: auth_headers(@admin),
        as: :json
    end

    assert_response :unprocessable_entity
  end

  test "admin can fetch all employees" do
    get "/api/v1/employees",
      headers: auth_headers(@admin),
      as: :json

    assert_response :ok
    assert_equal Employee.count, response.parsed_body["employees"].size
  end

  test "HR can fetch employee by id" do
    get "/api/v1/employees/#{@employee.id}",
      headers: auth_headers(@hr),
      as: :json

    assert_response :ok
    assert_equal @employee.id,
      response.parsed_body.dig("employee", "id")
  end

  test "unknown employee returns not found" do
    get "/api/v1/employees/#{SecureRandom.uuid}",
      headers: auth_headers(@admin),
      as: :json

    assert_response :not_found
  end

  test "HR can update employee details" do
    patch "/api/v1/employees/#{@employee.id}",
      params: {
        employee: { first_name: "Updated" }
      },
      headers: auth_headers(@hr),
      as: :json

    assert_response :ok
    assert_equal "Updated", @employee.reload.first_name
  end

  test "HR cannot change role through profile update" do
    patch "/api/v1/employees/#{@employee.id}",
      params: {
        employee: {
          first_name: "Amit",
          role: "admin"
        }
      },
      headers: auth_headers(@hr),
      as: :json

    assert_response :ok
    assert_equal "employee", @employee.reload.role
  end

  test "HR can deactivate employee" do
    patch "/api/v1/employees/#{@employee.id}/deactivate",
      headers: auth_headers(@hr),
      as: :json

    assert_response :ok
    assert_equal "inactive", @employee.reload.employment_status
  end

  test "HR can reactivate employee" do
    @employee.update!(employment_status: "inactive")

    patch "/api/v1/employees/#{@employee.id}/activate",
      headers: auth_headers(@hr),
      as: :json

    assert_response :ok
    assert_equal "active", @employee.reload.employment_status
  end

  test "already inactive employee cannot be deactivated again" do
    @employee.update!(employment_status: "inactive")

    patch "/api/v1/employees/#{@employee.id}/deactivate",
      headers: auth_headers(@hr),
      as: :json

    assert_response :unprocessable_entity
  end

  test "HR cannot deactivate admin" do
    patch "/api/v1/employees/#{@admin.id}/deactivate",
      headers: auth_headers(@hr),
      as: :json

    assert_response :forbidden
    assert_equal "active", @admin.reload.employment_status
  end

  test "employee response does not expose password digest" do
    get "/api/v1/employees/#{@employee.id}",
      headers: auth_headers(@admin),
      as: :json

    assert_response :ok
    assert_not response.parsed_body["employee"].key?("password_digest")
  end

  # Swadeeps's tests
  test "Hr can assign employee to a manager" do
    patch "/api/v1/employees/#{@employee.id}",
     params: {
      employee: {
        manager_id: @manager.id
      }
     },
     headers: auth_headers(@hr),
     as: :json

     assert_response :ok
     assert_equal @manager.id, @employee.reload.manager_id
  end

  test "Hr cannot assign an invalid manager to employee" do
    invalid_manager_id = SecureRandom.uuid

    patch "/api/v1/employees/#{@employee.id}",
      params: {
        employee: {
          manager_id: invalid_manager_id
        }
      },
      headers: auth_headers(@hr),
      as: :json

      assert_response :unprocessable_entity
      assert_nil @employee.reload.manager_id
  end

  private

  def create_employee(role)
    Employee.create!(
      email: "#{role}@example.com",
      password: "password123",
      role: role,
      first_name: "Test",
      last_name: "Employee",
      designation: "Developer",
      joining_date: Date.current
    )
  end

  def auth_headers(employee)
    {
      "Authorization" => "Bearer #{JsonWebToken.encode(employee.id)}"
    }
  end

  def valid_attributes
    {
      email: "newemployee@example.com",
      password: "password123",
      first_name: "Rahul",
      last_name: "Sharma",
      designation: "Developer",
      joining_date: Date.current
    }
  end

  def register_employee(current_employee, role)
    post "/api/v1/employees",
      params: {
        employee: valid_attributes.merge(role: role)
      },
      headers: auth_headers(current_employee),
      as: :json
  end
end
