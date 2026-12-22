class Employee < ApplicationRecord
    after_create :generate_employee_code # generating employee code

    belongs_to :manager,
              class_name: "Employee",
              foreign_key: "manager_id",
              optional: true

    has_many :team_members,
         class_name: "Employee",
         foreign_key: "manager_id"

    belongs_to :user, optional: true, inverse_of: :employee
    # validations
    validates :employee_code,
    presence: true,
    uniqueness: true,
    format: {
    with: /\AXP\d+\z/,
    message: "must start with 'XP' followed by digits" },
    on: :update # we are validating this afer updating because we are generating employee code after creating the record

    validates :first_name, :last_name, :designation, :joining_date,
    presence: true

    validates :employment_status,
    inclusion:  { in: %w[active inactive] }

    private
    # generating employee code
    def generate_employee_code
      update!(employee_code: "XP#{id}")
    end
end
