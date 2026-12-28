class LeaveRequest < ApplicationRecord
  belongs_to :employee
  belongs_to :reviewed_by,
              class_name: "Employee",
              optional: true

  before_validation :set_default_status, on: :create

  validates :start_date, :end_date, :leave_type, :reason, presence: true

  validates :leave_type,
            inclusion: { in: %w[ LWP PL ] }

  validates :status,
            inclusion: { in: %w[ pending approved rejected ] }

  validate :end_date_after_start_date

  validate :prevent_over_lapping_leave

  private
  def end_date_after_start_date
    return unless  start_date && end_date

    if end_date < start_date
      errors.add(:end_date, "must be on or after the start date")
    end
  end

  def prevent_over_lapping_leave
    existing_leave = employee.leave_requests
                            .where.not(id: id)
                            .where.not(status: "rejected")
                            .where(
                              "start_date <= ? AND end_date >= ?",
                              end_date,
                              start_date
                            )

    if existing_leave.exists?
      errors.add(:start_date, "overlaps with an existing leave request")
    end
  end

  def set_default_status
    self.status = "pending"
  end
end
