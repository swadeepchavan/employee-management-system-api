require "test_helper"

class AuthenticationControllerTest < ActionDispatch::IntegrationTest
  test "employee can log in and view their profile" do
    employee = Employee.create!(
      email: "employee@example.com",
      password: "password123",
      first_name: "Taylor",
      last_name: "Employee",
      designation: "Developer",
      joining_date: Date.current
    )

    JsonWebToken.stub(:secret_key, "test-jwt-secret") do
      post "/login",
        params: { email: employee.email, password: "password123" },
        as: :json

      assert_response :ok
      token = response.parsed_body.fetch("token")
      assert token.present?

      get "/me",
        headers: { "Authorization" => "Bearer #{token}" },
        as: :json

      assert_response :ok
      assert_equal employee.id, response.parsed_body["id"]
      assert_equal employee.email, response.parsed_body["email"]
    end
  end
end
