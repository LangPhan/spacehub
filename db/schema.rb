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

ActiveRecord::Schema[7.2].define(version: 2026_12_06_000005) do
  create_table "amenities", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.string "name", null: false
    t.string "icon", default: "bi-check-circle", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_amenities_on_name", unique: true
  end

  create_table "bookings", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.bigint "space_id", null: false
    t.bigint "customer_id", null: false
    t.datetime "start_time", null: false
    t.datetime "end_time", null: false
    t.integer "guests_count", default: 1, null: false
    t.decimal "subtotal", precision: 10, scale: 2, null: false
    t.decimal "service_fee", precision: 10, scale: 2, null: false
    t.decimal "tax_amount", precision: 10, scale: 2, default: "0.0", null: false
    t.decimal "total_amount", precision: 10, scale: 2, null: false
    t.integer "status", default: 0, null: false
    t.integer "payment_status", default: 0, null: false
    t.string "stripe_session_id"
    t.string "stripe_payment_intent_id"
    t.datetime "confirmed_at"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["customer_id", "status"], name: "index_bookings_on_customer_id_and_status"
    t.index ["customer_id"], name: "index_bookings_on_customer_id"
    t.index ["space_id", "status", "start_time", "end_time"], name: "idx_on_space_id_status_start_time_end_time_475498799b"
    t.index ["space_id"], name: "index_bookings_on_space_id"
    t.index ["stripe_session_id"], name: "index_bookings_on_stripe_session_id", unique: true
  end

  create_table "reviews", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.bigint "space_id", null: false
    t.bigint "user_id", null: false
    t.integer "rating", null: false
    t.text "comment", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["space_id", "user_id"], name: "index_reviews_on_space_id_and_user_id", unique: true
    t.index ["space_id"], name: "index_reviews_on_space_id"
    t.index ["user_id"], name: "index_reviews_on_user_id"
  end

  create_table "space_amenities", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.bigint "space_id", null: false
    t.bigint "amenity_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["amenity_id"], name: "index_space_amenities_on_amenity_id"
    t.index ["space_id", "amenity_id"], name: "index_space_amenities_on_space_id_and_amenity_id", unique: true
    t.index ["space_id"], name: "index_space_amenities_on_space_id"
  end

  create_table "spaces", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.bigint "host_id", null: false
    t.string "name", null: false
    t.string "slug", null: false
    t.text "description"
    t.integer "category", default: 0, null: false
    t.integer "capacity", default: 4, null: false
    t.decimal "hourly_rate", precision: 10, scale: 2, null: false
    t.string "currency", default: "SGD", null: false
    t.string "address", null: false
    t.string "city", null: false
    t.string "country", default: "Singapore", null: false
    t.decimal "latitude", precision: 10, scale: 6
    t.decimal "longitude", precision: 10, scale: 6
    t.string "cover_image"
    t.integer "status", default: 1, null: false
    t.integer "bookings_count", default: 0, null: false
    t.decimal "average_rating", precision: 3, scale: 2, default: "0.0", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["host_id", "status"], name: "index_spaces_on_host_id_and_status"
    t.index ["host_id"], name: "index_spaces_on_host_id"
    t.index ["latitude", "longitude"], name: "index_spaces_on_latitude_and_longitude"
    t.index ["slug"], name: "index_spaces_on_slug", unique: true
    t.index ["status", "city", "category"], name: "index_spaces_on_status_and_city_and_category"
  end

  create_table "users", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.string "full_name", null: false
    t.integer "role", default: 0, null: false
    t.string "phone"
    t.string "api_token"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["api_token"], name: "index_users_on_api_token", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role"], name: "index_users_on_role"
  end

  add_foreign_key "bookings", "spaces"
  add_foreign_key "bookings", "users", column: "customer_id"
  add_foreign_key "reviews", "spaces"
  add_foreign_key "reviews", "users"
  add_foreign_key "space_amenities", "amenities"
  add_foreign_key "space_amenities", "spaces"
  add_foreign_key "spaces", "users", column: "host_id"
end
