class CreateEmployees < ActiveRecord::Migration[8.1]
  def change
    create_table :employees do |t|
      t.string :employee_code, null: false
      t.string :first_name, null: false
      t.string :last_name, null: false
      t.string :phone
      t.string :designation, null: false
      t.date :joining_date, null: false
      t.string :employment_status, null: false, default: "active"

      t.timestamps
    end

    add_index :employees, :employee_code, unique: true
  end
end
