require "test_helper"
require "securerandom"

class DepartmentTest < ActiveSupport::TestCase
  test "department should be valid" do
    department = Department.new(name: "Marketing")

    assert department.valid?
  end

  test "department name should be present" do
    department = Department.new(name: nil)

    assert_not department.valid?
    assert department.errors[:name].any?
  end

  test "department name cannot contain only spaces" do
    department = Department.new(name: "   ")

    assert_not department.valid?
    assert department.errors[:name].any?
  end

  test "department name should be unique" do
    name = "Engineering-#{SecureRandom.hex(6)}"

    Department.create!(name: name)

    department = Department.new(name: name)

    assert_not department.valid?
    assert department.errors[:name].any?
  end

  test "department name uniqueness should be case insensitive" do
    name = "Engineering-#{SecureRandom.hex(6)}"

    Department.create!(name: name)

    department = Department.new(name: name.downcase)

    assert_not department.valid?
    assert department.errors[:name].any?
  end

  test "department name should remove surrounding spaces" do
    department = Department.new(name: "  Marketing  ")

    assert_equal "Marketing", department.name
  end

  test "department should be active by default" do
    department = Department.new(name: "Marketing")

    assert_equal true, department.active
  end

  test "department can be inactive" do
    department = Department.new(name: "Marketing", active: false)

    assert department.valid?
  end

  test "department active status cannot be nil" do
    department = Department.new(name: "Marketing", active: nil)

    assert_not department.valid?
    assert department.errors[:active].any?
  end

  test "department description should be optional" do
    department = Department.new(name: "Marketing", description: nil)

    assert department.valid?
  end
end
