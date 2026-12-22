# require "test_helper"

# class UserTest < ActiveSupport::TestCase
#   # test "the truth" do
#   #   assert true
#   # end

#   def setup
#     @user = User.new(
#       email: "nishant@example.com",
#       password: "ExamplePassword123"
#     )
#   end

#   test "should be valid" do
#     assert @user.valid?
#   end

#   test "email should be present" do
#     @user.email = nil
#     assert_not @user.valid?
#     assert_includes @user.errors[:email], "can't be blank"
#   end

#   test "email should have a valid format" do
#     @user.email = "invalidemail"
#     assert_not @user.valid?
#     assert_includes @user.errors[:email], "is invalid"
#   end

#   test "email should be unique" do
#     @user.save!
#     duplicate_user = @user.dup
#     assert_not duplicate_user.valid?
#     assert_includes duplicate_user.errors[:email], "has already been taken"
#   end

#   test "email should be normalized" do
#     @user.email = " NISHANT@EXAMPLE.COM "
#     assert_equal "nishant@example.com", @user.email
#   end

#   test "password should be present" do
#     @user.password = nil
#     assert_not @user.valid?
#     assert_includes @user.errors[:password], "can't be blank"
#   end

#   test "password shorter than 6 characters should be rejected" do
#     @user.password = "a" * 5
#     assert_not @user.valid?
#     assert @user.errors[:password].any?
#   end

#   test "password with 6 or more characters should be accepted" do
#     @user.password = "a" * 6
#     @user.password_confirmation = @user.password
#     assert @user.valid?
#   end

#   test "password confirmation should match" do
#     @user.password_confirmation = "DifferentPassword123"
#     assert_not @user.valid?
#     assert @user.errors[:password_confirmation].any?
#   end

#   test "authentication with correct password" do
#     assert_equal @user, @user.authenticate("ExamplePassword123")
#   end

#   test "authentication with incorrect password" do
#     assert_not @user.authenticate("wrongpassword")
#   end

#   test "email can be updated without password" do
#     @user.save!
#     user = User.find(@user.id)

#     assert user.update(email: "updated@example.com")
#   end

#   test "short password should be rejected on update" do
#     @user.save!
#     assert_not @user.update(password: "abc")
#     assert @user.errors[:password].any?
#   end

#   test "default role should be employee" do
#     assert_equal "employee", @user.role
#     assert @user.employee?
#   end

#   test "invalid role should be rejected" do
#     @user.role = "superadmin"
#     assert_not @user.valid?
#     assert @user.errors[:role].any?
#   end

#   test "only one admin should be allowed" do
#     @user.role = "admin"
#     @user.save!

#     another_admin = @user.dup
#     another_admin.email = "admin2@example.com"
#     assert_not another_admin.valid?
#     assert_includes another_admin.errors[:role], "has already been taken"
#   end

#   test "multiple hr accounts should be allowed" do
#     @user.role =  :hr
#     @user.save!
#     another_hr = @user.dup
#     another_hr.email = "hr2@example.com"
#     assert another_hr.valid?
#   end
# end
