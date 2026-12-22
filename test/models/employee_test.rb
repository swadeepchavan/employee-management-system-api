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
