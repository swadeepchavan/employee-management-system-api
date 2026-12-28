class AddDepartmentToEmployees < ActiveRecord::Migration[8.1]
  def change
    add_reference :employees, :department, type: :uuid, null: true, foreign_key: true
  end
end
