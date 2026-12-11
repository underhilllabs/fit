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

ActiveRecord::Schema[8.0].define(version: 2026_12_11_160000) do
  create_table "activities", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "activity_type_id", null: false
    t.date "performed_on", null: false
    t.integer "duration_minutes"
    t.decimal "distance", precision: 8, scale: 2
    t.string "distance_unit", default: "km", null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["activity_type_id"], name: "index_activities_on_activity_type_id"
    t.index ["user_id", "performed_on"], name: "index_activities_on_user_id_and_performed_on"
    t.index ["user_id"], name: "index_activities_on_user_id"
  end

  create_table "activity_types", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "name", null: false
    t.string "color", null: false
    t.string "icon"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "counts_toward_goal", default: true, null: false
    t.index ["user_id", "name"], name: "index_activity_types_on_user_id_and_name", unique: true
    t.index ["user_id"], name: "index_activity_types_on_user_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "weekly_minutes_goal", default: 150, null: false
    t.integer "weekly_minutes_minimum", default: 90, null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  add_foreign_key "activities", "activity_types"
  add_foreign_key "activities", "users"
  add_foreign_key "activity_types", "users"
  add_foreign_key "sessions", "users"
end
