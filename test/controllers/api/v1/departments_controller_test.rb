require "test_helper"
require "securerandom"

class Api::V1::DepartmentsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = create_employee("admin")
    @hr = create_employee("hr")
    @manager = create_employee("manager")
    @employee = create_employee("employee")

    @department = Department.create!(
      name: "Engineering-#{SecureRandom.hex(6)}",
      description: "Software development"
    )
  end

  # Department creation

  test "admin can create department" do
    assert_difference("Department.count", 1) do
      post "/api/v1/departments",
        params: { department: valid_attributes },
        headers: auth_headers(@admin),
        as: :json
    end

    assert_response :created
    assert response.parsed_body["department"].present?
  end

  test "HR can create department" do
    assert_difference("Department.count", 1) do
      post "/api/v1/departments",
        params: { department: valid_attributes },
        headers: auth_headers(@hr),
        as: :json
    end

    assert_response :created
  end

  test "manager cannot create department" do
    assert_no_difference("Department.count") do
      post "/api/v1/departments",
        params: { department: valid_attributes },
        headers: auth_headers(@manager),
        as: :json
    end

    assert_response :forbidden
  end

  test "employee cannot create department" do
    assert_no_difference("Department.count") do
      post "/api/v1/departments",
        params: { department: valid_attributes },
        headers: auth_headers(@employee),
        as: :json
    end

    assert_response :forbidden
  end

  test "department creation without token returns unauthorized" do
    assert_no_difference("Department.count") do
      post "/api/v1/departments",
        params: { department: valid_attributes },
        as: :json
    end

    assert_response :unauthorized
  end

  test "department cannot be created without name" do
    assert_no_difference("Department.count") do
      post "/api/v1/departments",
        params: { department: { name: "" } },
        headers: auth_headers(@admin),
        as: :json
    end

    assert_response :unprocessable_entity
    assert response.parsed_body["errors"].any?
  end

  test "duplicate department name should be rejected" do
    assert_no_difference("Department.count") do
      post "/api/v1/departments",
        params: { department: { name: @department.name.downcase } },
        headers: auth_headers(@admin),
        as: :json
    end

    assert_response :unprocessable_entity
  end

  # Fetch departments

  test "admin can fetch all departments" do
    get "/api/v1/departments",
      headers: auth_headers(@admin),
      as: :json

    assert_response :ok
    assert_equal Department.count, response.parsed_body["departments"].size
  end

  test "employee can fetch all departments" do
    get "/api/v1/departments",
      headers: auth_headers(@employee),
      as: :json

    assert_response :ok
  end

  test "manager can fetch department by id" do
    get "/api/v1/departments/#{@department.id}",
      headers: auth_headers(@manager),
      as: :json

    assert_response :ok
    assert_equal @department.id,
      response.parsed_body.dig("department", "id")
  end

  test "unknown department returns not found" do
    get "/api/v1/departments/#{SecureRandom.uuid}",
      headers: auth_headers(@admin),
      as: :json

    assert_response :not_found
  end

  test "fetching departments without token returns unauthorized" do
    get "/api/v1/departments", as: :json

    assert_response :unauthorized
  end

  # Update department

  test "admin can update department" do
    new_name = "Updated-#{SecureRandom.hex(6)}"

    patch "/api/v1/departments/#{@department.id}",
      params: { department: { name: new_name } },
      headers: auth_headers(@admin),
      as: :json

    assert_response :ok
    assert_equal new_name, @department.reload.name
  end

  test "HR can update department" do
    patch "/api/v1/departments/#{@department.id}",
      params: { department: { description: "Updated description" } },
      headers: auth_headers(@hr),
      as: :json

    assert_response :ok
    assert_equal "Updated description", @department.reload.description
  end

  test "employee cannot update department" do
    original_name = @department.name

    patch "/api/v1/departments/#{@department.id}",
      params: { department: { name: "Updated" } },
      headers: auth_headers(@employee),
      as: :json

    assert_response :forbidden
    assert_equal original_name, @department.reload.name
  end

  test "department cannot be updated with blank name" do
    patch "/api/v1/departments/#{@department.id}",
      params: { department: { name: "" } },
      headers: auth_headers(@admin),
      as: :json

    assert_response :unprocessable_entity
  end

  test "active status cannot be changed through normal update" do
    patch "/api/v1/departments/#{@department.id}",
      params: {
        department: {
          description: "Updated description",
          active: false
        }
      },
      headers: auth_headers(@admin),
      as: :json

    assert_response :ok
    assert @department.reload.active?
  end

  # Deactivate department

  test "admin can deactivate department" do
    patch "/api/v1/departments/#{@department.id}/deactivate",
      headers: auth_headers(@admin),
      as: :json

    assert_response :ok
    assert_not @department.reload.active?
  end

  test "HR can deactivate department" do
    patch "/api/v1/departments/#{@department.id}/deactivate",
      headers: auth_headers(@hr),
      as: :json

    assert_response :ok
    assert_not @department.reload.active?
  end

  test "already inactive department cannot be deactivated again" do
    @department.update!(active: false)

    patch "/api/v1/departments/#{@department.id}/deactivate",
      headers: auth_headers(@admin),
      as: :json

    assert_response :unprocessable_entity
  end

  test "manager cannot deactivate department" do
    patch "/api/v1/departments/#{@department.id}/deactivate",
      headers: auth_headers(@manager),
      as: :json

    assert_response :forbidden
    assert @department.reload.active?
  end

  # Activate department

  test "admin can activate department" do
    @department.update!(active: false)

    patch "/api/v1/departments/#{@department.id}/activate",
      headers: auth_headers(@admin),
      as: :json

    assert_response :ok
    assert @department.reload.active?
  end

  test "already active department cannot be activated again" do
    patch "/api/v1/departments/#{@department.id}/activate",
      headers: auth_headers(@admin),
      as: :json

    assert_response :unprocessable_entity
  end

  test "employee cannot activate department" do
    @department.update!(active: false)

    patch "/api/v1/departments/#{@department.id}/activate",
      headers: auth_headers(@employee),
      as: :json

    assert_response :forbidden
    assert_not @department.reload.active?
  end

  # Fetch employees by department

  test "admin can fetch employees of a department" do
    @employee.update!(department: @department)

    get "/api/v1/departments/#{@department.id}/employees",
      headers: auth_headers(@admin),
      as: :json

    assert_response :ok
    assert_equal 1, response.parsed_body["total_employees"]
    assert_equal @employee.id,
      response.parsed_body["employees"].first["id"]
  end

  test "HR can fetch employees of a department" do
    @employee.update!(department: @department)

    get "/api/v1/departments/#{@department.id}/employees",
      headers: auth_headers(@hr),
      as: :json

    assert_response :ok
    assert_equal 1, response.parsed_body["employees"].size
  end

  test "manager cannot fetch department employees" do
    get "/api/v1/departments/#{@department.id}/employees",
      headers: auth_headers(@manager),
      as: :json

    assert_response :forbidden
  end

  test "employee cannot fetch department employees" do
    get "/api/v1/departments/#{@department.id}/employees",
      headers: auth_headers(@employee),
      as: :json

    assert_response :forbidden
  end

  test "department without employees returns empty array" do
    get "/api/v1/departments/#{@department.id}/employees",
      headers: auth_headers(@admin),
      as: :json

    assert_response :ok
    assert_equal 0, response.parsed_body["total_employees"]
    assert_empty response.parsed_body["employees"]
  end

  test "department employees response does not expose password digest" do
    @employee.update!(department: @department)

    get "/api/v1/departments/#{@department.id}/employees",
      headers: auth_headers(@admin),
      as: :json

    assert_response :ok
    assert_not response.parsed_body["employees"].first.key?("password_digest")
  end

  private

  def create_employee(role)
    Employee.create!(
      email: "#{role}-#{SecureRandom.hex(6)}@example.com",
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
      name: "Marketing-#{SecureRandom.hex(6)}",
      description: "Marketing operations"
    }
  end
end
