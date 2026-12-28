# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_28_071040) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "employees", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "role", default: "employee", null: false
    t.string "first_name", null: false
    t.string "last_name", null: false
    t.string "phone"
    t.string "designation", null: false
    t.date "joining_date", null: false
    t.string "employment_status", default: "active", null: false
    t.uuid "manager_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_employees_on_email", unique: true
    t.index ["manager_id"], name: "index_employees_on_manager_id"
    t.index ["role"], name: "index_employees_single_admin", unique: true, where: "((role)::text = 'admin'::text)"
  end

  create_table "leave_requests", force: :cascade do |t|
    t.uuid "employee_id", null: false
    t.date "start_date", null: false
    t.date "end_date", null: false
    t.string "leave_type", null: false
    t.text "reason", null: false
    t.string "status", default: "pending", null: false
    t.uuid "reviewed_by_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["employee_id"], name: "index_leave_requests_on_employee_id"
    t.index ["reviewed_by_id"], name: "index_leave_requests_on_reviewed_by_id"
  end

  add_foreign_key "employees", "employees", column: "manager_id"
  add_foreign_key "leave_requests", "employees"
  add_foreign_key "leave_requests", "employees", column: "reviewed_by_id"
end
