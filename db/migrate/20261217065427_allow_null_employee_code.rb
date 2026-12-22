class AllowNullEmployeeCode < ActiveRecord::Migration[8.1]
  def change
    change_column_null :employees, :employee_code, true
  end
end
