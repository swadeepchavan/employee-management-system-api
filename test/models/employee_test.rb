require "test_helper"

class EmployeeTest < ActiveSupport::TestCase
  test "normalizes email and defaults to employee role" do
    employee = build_employee(email: "  EMPLOYEE@example.com ")

    assert employee.valid?
    assert_equal "employee@example.com", employee.email
    assert_equal "employee", employee.role
  end

  test "rejects missing profile fields and unsupported roles" do
    employee = build_employee(first_name: nil, role: "owner")

    assert_not employee.valid?
    assert_includes employee.errors[:first_name], "can't be blank"
    assert employee.errors[:role].any?
  end

  test "employee should be valid" do
    employee = build_employee

    assert employee.valid?
  end

  test "email should be present" do
    employee = build_employee(email: nil)

    assert_not employee.valid?
    assert employee.errors[:email].any?
  end

  test "email should be unique" do
    build_employee.save!

    duplicate = build_employee

    assert_not duplicate.valid?
    assert duplicate.errors[:email].any?
  end

  test "invalid email should be rejected" do
    employee = build_employee(email: "invalidemail")

    assert_not employee.valid?
    assert employee.errors[:email].any?
  end

  test "password shorter than six characters is invalid" do
    employee = build_employee(password: "12345")

    assert_not employee.valid?
    assert employee.errors[:password].any?
  end

  test "only one admin should be allowed" do
    build_employee(
      email: "admin1@example.com",
      role: "admin"
    ).save!

    second_admin = build_employee(
      email: "admin2@example.com",
      role: "admin"
    )

    assert_not second_admin.valid?
    assert second_admin.errors[:role].any?
  end

  test "default employment status should be active" do
    employee = build_employee

    assert_equal "active", employee.employment_status
  end

  test "invalid employment status should be rejected" do
    employee = build_employee(employment_status: "unknown")

    assert_not employee.valid?
    assert employee.errors[:employment_status].any?
  end



  private

  def build_employee(attributes = {})
    Employee.new({
      email: "employee@example.com",
      password: "password123",
      first_name: "Taylor",
      last_name: "Employee",
      designation: "Developer",
      joining_date: Date.current
    }.merge(attributes))
  end
end
