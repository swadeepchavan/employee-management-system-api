class Employee < ApplicationRecord
  has_secure_password

  # Manager hierarchy
  belongs_to :manager,
             class_name: "Employee",
             foreign_key: "manager_id",
             optional: true,
             inverse_of: :team_members # this is the inverse association for the manager relationship, it helps Rails understand the relationship between an employee and their manager, allowing for easier querying and manipulation of the associated records.

  has_many :team_members,
           class_name: "Employee",
           foreign_key: "manager_id",
           dependent: :nullify,
           inverse_of: :manager # we need to specify the inverse_of for the team_members association as well, so that Rails can correctly associate team members with their manager.

  # An employee can have the multiple leave requests
  has_many :leave_requests, dependent: :destroy
  # Role management
  enum :role, {
    employee: "employee",
    manager: "manager",
    admin: "admin",
    hr: "hr"
  }, validate: true

  # Email normalization
  normalizes :email, with: ->(email) { email.downcase.strip }

  # Validations
  validates :email,
            presence: true,
            uniqueness: true,
            format: { with: URI::MailTo::EMAIL_REGEXP }

  validates :role, uniqueness: true, if: :admin?

  validates :password,
            length: { minimum: 6 },
            allow_nil: true

  validates :first_name, :last_name, :designation, :joining_date,
            presence: true

  validates :employment_status,
            inclusion: { in: %w[active inactive] }
end
