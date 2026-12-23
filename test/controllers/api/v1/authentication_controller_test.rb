require "test_helper"

class Api::V1::AuthenticationControllerTest < ActionDispatch::IntegrationTest
  setup do
    @employee = Employee.create!(
      email: "employee@example.com",
      password: "password123",
      first_name: "Amit",
      last_name: "Sharma",
      designation: "Developer",
      joining_date: Date.current
    )
  end

  test "login with valid credentials returns a token" do
    post "/api/v1/login",
      params: {
        email: @employee.email,
        password: "password123"
      },
      as: :json

    assert_response :ok
    assert response.parsed_body["token"].present?
    assert_equal @employee.email,
      response.parsed_body.dig("employee", "email")
  end

  test "login with incorrect password returns unauthorized" do
    post "/api/v1/login",
      params: {
        email: @employee.email,
        password: "wrongpassword"
      },
      as: :json

    assert_response :unauthorized
  end

  test "login with unknown email returns unauthorized" do
    post "/api/v1/login",
      params: {
        email: "unknown@example.com",
        password: "password123"
      },
      as: :json

    assert_response :unauthorized
  end

  test "inactive employee cannot login" do
    @employee.update!(employment_status: "inactive")

    post "/api/v1/login",
      params: {
        email: @employee.email,
        password: "password123"
      },
      as: :json

    assert_response :forbidden
    assert_nil response.parsed_body["token"]
  end

  test "me with valid login token returns employee details" do
    post "/api/v1/login",
      params: {
        email: @employee.email,
        password: "password123"
      },
      as: :json

    assert_response :ok
    token = response.parsed_body.fetch("token")

    get "/api/v1/me",
      headers: {
        "Authorization" => "Bearer #{token}"
      },
      as: :json

    assert_response :ok
    assert_equal @employee.id,
      response.parsed_body.dig("employee", "id")
    assert_equal @employee.email,
      response.parsed_body.dig("employee", "email")
  end

  test "me without token returns unauthorized" do
    get "/api/v1/me", as: :json

    assert_response :unauthorized
  end

  test "me with invalid token returns unauthorized" do
    get "/api/v1/me",
      headers: {
        "Authorization" => "Bearer invalidtoken"
      },
      as: :json

    assert_response :unauthorized
  end

  test "me with expired token returns unauthorized" do
    token = JsonWebToken.encode(@employee.id, 1.minute.ago)

    get "/api/v1/me",
      headers: {
        "Authorization" => "Bearer #{token}"
      },
      as: :json

    assert_response :unauthorized
  end

  test "inactive employee cannot access me using existing token" do
    token = JsonWebToken.encode(@employee.id)

    @employee.update!(employment_status: "inactive")

    get "/api/v1/me",
      headers: {
        "Authorization" => "Bearer #{token}"
      },
      as: :json

    assert_response :forbidden
  end

  test "deleted employee cannot access me using existing token" do
    token = JsonWebToken.encode(@employee.id)

    @employee.destroy!

    get "/api/v1/me",
      headers: {
        "Authorization" => "Bearer #{token}"
      },
      as: :json

    assert_response :unauthorized
  end
end
