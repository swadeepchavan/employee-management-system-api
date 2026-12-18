class User < ApplicationRecord
  has_secure_password

  enum :role, {
    employee: "employee",
    manager: "manager",
    admin: "admin",
    hr: "hr"
  }, validate: true

  normalizes :email, with: ->(email) { email.downcase.strip }

  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :role, uniqueness: true, if: :admin?

  validates :password, length: { minimum: 15 }, allow_nil: true

  validates :role, uniqueness: true, if: :admin?

end
