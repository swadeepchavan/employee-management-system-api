class AddSingleAdminConstraintToUsers < ActiveRecord::Migration[8.1]
  def change
    add_index :users, :role, unique: true, where: "role = 'admin'", name: 'index_users_single_admin'
  end
end
