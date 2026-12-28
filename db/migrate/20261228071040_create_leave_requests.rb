class CreateLeaveRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :leave_requests do |t|
      t.references :employee,
                   type: :uuid,
                   null: false,
                   foreign_key: true

      t.date :start_date, null: false
      t.date :end_date, null: false

      t.string :leave_type, null: false
      t.text :reason, null: false

      t.string :status, null: false, default: "pending"

      t.references :reviewed_by,
                   type: :uuid,
                   foreign_key: { to_table: :employees }

      t.timestamps
    end
  end
end
