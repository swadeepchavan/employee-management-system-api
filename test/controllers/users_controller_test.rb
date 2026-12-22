require "test_helper"

class UsersControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = User.create!(
      email: "admin@example.com",
      password: "password123",
      role: "admin"
    )

    @hr = User.create!(
      email: "hr@example.com",
      password: "password123",
      role: "hr"
    )

    @manager = User.create!(
      email: "manager@example.com",
      password: "password123",
      role: "manager"
    )

    @employee = User.create!(
      email: "employee@example.com",
      password: "password123",
      role: "employee"
    )
  end

  test "admin can create hr" do
    assert_difference("User.count", 1) do
      create_user(@admin, "hr")
    end

    assert_response :created
  end

  test "hr can create another hr" do
    create_user(@hr, "hr")
    assert_response :created
  end

  test "hr can create manager" do
    create_user(@hr, "manager")
    assert_response :created
  end

  test "hr can create employee" do
    create_user(@hr, "employee")
    assert_response :created
  end

  test "admin cannot create another admin" do
    assert_no_difference("User.count") do
      create_user(@admin, "admin")
    end

    assert_response :forbidden
  end

  test "hr cannot create admin" do
    create_user(@hr, "admin")
    assert_response :forbidden
  end

  test "manager cannot create employee" do
    create_user(@manager, "employee")
    assert_response :forbidden
  end

  test "employee cannot create another employee" do
    create_user(@employee, "employee")
    assert_response :forbidden
  end

  test "user creation without token is unauthorized" do
    post "/users", params: {
      user: {
        email: "new@example.com",
        password: "password123",
        role: "employee"
      }
    }, as: :json

    assert_response :unauthorized
  end

  private

  def create_user(current_user, role)
    token = JsonWebToken.encode(current_user.id)

    post "/users",
      params: {
        user: {
          email: "new@example.com",
          password: "password123",
          role: role
        }
      },
      headers: {
        "Authorization" => "Bearer #{token}"
      },
      as: :json
  end
end
