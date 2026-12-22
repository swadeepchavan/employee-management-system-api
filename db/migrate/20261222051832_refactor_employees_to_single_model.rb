class RefactorEmployeesToSingleModel < ActiveRecord::Migration[8.1]
  def up
    drop_table :employees
    drop_table :users

    create_table :employees, id: :uuid do |t|
      # Authentication details
      t.string :email, null: false
      t.string :password_digest, null: false
      t.string :role, null: false, default: "employee"

      # Employee details
      t.string :first_name, null: false
      t.string :last_name, null: false
      t.string :phone
      t.string :designation, null: false
      t.date :joining_date, null: false
      t.string :employment_status, null: false, default: "active"

      # Manager hierarchy
      t.references :manager, type: :uuid, foreign_key: { to_table: :employees }

      t.timestamps
    end

    add_index :employees, :email, unique: true

    add_index :employees, :role,
              unique: true,
              where: "role = 'admin'",
              name: "index_employees_single_admin"
  end

  def down
  raise ActiveRecord::IrreversibleMigration,
        "Cannot automatically restore the previous Employee and User tables."
  end
end
