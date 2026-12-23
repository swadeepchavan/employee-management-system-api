# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
#

# if Rails.env.development?
#   if User.exists?(role: "admin")
#     puts "Admin already exists"
#   else
#     User.create!(
#       email: ENV.fetch("ADMIN_EMAIL"),
#       password: ENV.fetch("ADMIN_PASSWORD"),
#       rile: "admin"
#     )

#     puts "Admin created successfully"
#   end
# end
#
admin = Employee.find_or_initialize_by(role: "admin")

if admin.new_record?
  admin.assign_attributes(
    first_name: "System",
    last_name: "Admin",
    email: ENV.fetch("ADMIN_EMAIL"),
    password: ENV.fetch("ADMIN_PASSWORD"),
    designation: "Administrator",
    joining_date: Date.current,
    employment_status: "active"
  )

  admin.save!

  puts "Admin created successfully."
else
  puts "Admin already exists."
end
