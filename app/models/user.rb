class User < ApplicationRecord
  has_secure_password
  has_one :employee, inverse_of: :user, autosave: true

  enum :role, {
    employee: "employee",
    manager: "manager",
    admin: "admin",
    hr: "hr"
  }, validate: true

  normalizes :email, with: ->(email) { email.downcase.strip }

  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :role, uniqueness: true, if: :admin?

  validates :password, length: { minimum: 6 }, allow_nil: true

  def active_for_authentication?
    return true if admin? && employee.nil?

    employee&.employment_status == "active"
  end
end
