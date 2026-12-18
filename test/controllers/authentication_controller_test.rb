require "test_helper"

class AuthenticationControllerTest < ActionDispatch::IntegrationTest
  # test "the truth" do
  #   assert true
  # end
  # 
  setup do
    @user = User.create!(email: "test@example.com", password: "password123", role: "employee")
  end

  test "login with valid credentials returns a token" do
    post "/login", params: { email: @user.email, password: "password123" }, as: :json
    assert_response :success
    assert response.parsed_body["token"].present?
  end

  test "login with invalid credentials" do
    post "/login", params: { email: @user.email, password: "wrongpassword" }, as: :json
    assert_response :unauthorized
  end

  test "me returns current user with valid token" do
    token = JsonWebToken.encode(@user.id)

    get "/me", headers: {
      "Authorization" => "Bearer #{token}"
      }, as: :json

      assert_response :ok
      assert_equal @user.id, response.parsed_body["id"]
      assert_equal @user.email, response.parsed_body["email"]
  end

  test "me without token returns unauthorized" do
    get "/me", as: :json

    assert_response :unauthorized
  end

  test "me with invalid token returns unauthorized" do
    get "/me", headers: {
      "Authorization" => "Bearer invalidtoken"
    }, as: :json

    assert_response :unauthorized
  end

  test "me with expired token returns unauthorized" do 
    token = JsonWebToken.encode(@user.id, 1.minute.ago)

    get "/me", headers: {
      "Authorization" => "Bearer #{token}"
    }, as: :json

    assert_response :unauthorized
  end
end
