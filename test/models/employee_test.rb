require "test_helper"

class EmployeeTest < ActiveSupport::TestCase

  # Test to ensure that an employee can be created successfully and that the employee code is generated correctly.
  test "should create employee with generated employee code" do

    employee = Employee.create(
      first_name: "Jane",
      last_name: "juliet",
      phone: "9876543210",
      designation: "Backend Developer",
      joining_date: Date.today,
      employment_status: "active"
    )

    assert employee.persisted?, "Employee should be saved successfully"
    assert_not employee.employee_code.blank?, "Employee code should be generated"
    assert_match(/\AXP\d+\z/, employee.employee_code, "Employee code should start with 'XP' followed by digits")
  end

  # Test to ensure that an employee cannot be created without a first name
  test "should not create employe without first name" do
    employee = Employee.create(
      first_name: nil,
      last_name: "Smith",
      phone: "1234567890",
      designation: "Frontend Developer",
      joining_date: Date.today,
      employment_status: "active"
    )
    assert_not employee.persisted?, "Employee should not be saved without a first name"
    assert_includes employee.errors[:first_name], "can't be blank"
  end

 # Test to ensure no two employees can have the same employee code
#  test "should not allow duplicate employee codes" do
#   emp1 = Employee.create!(
#     employee_code: "XP100",
#     first_name: "Alice",
#     last_name: "Smith",
#     designation: "Developer",
#     joining_date: Date.current,
#     employment_status: "active"
#   )

#   emp2 = Employee.create(
#     employee_code: "XP100",
#     first_name: "Bob",
#     last_name: "Smith",
#     designation: "Manager",
#     joining_date: Date.current,
#     employment_status: "active"
#   )

#   assert emp1.persisted?
#   assert_not emp2.persisted?
#   assert_includes emp2.errors[:employee_code], "has already been taken"
#   end

  test "should not allow invalid employee status" do
    employee = Employee.create(
      first_name: "Charlie",
      last_name: "Brown",
      phone: "5555555555",
      designation: "Designer",
      joining_date: Date.today,
      employment_status: "unknown" # Invalid status
    )

    assert_not employee.persisted?, "Employee should not be saved with an invalid employment status"
    assert_includes employee.errors[:employment_status], "is not included in the list"
  end
 end
