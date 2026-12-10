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

ActiveRecord::Schema[8.1].define(version: 2026_12_10_213907) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "employees", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.string "employee_type"
    t.string "tech_stack"
    t.string "experience"
    t.string "location"
    t.string "vendor_name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_employees_on_email", unique: true
    t.index ["experience"], name: "index_employees_on_experience"
    t.index ["location"], name: "index_employees_on_location"
    t.index ["tech_stack"], name: "index_employees_on_tech_stack"
    t.index ["vendor_name"], name: "index_employees_on_vendor_name"
  end

  create_table "import_errors", force: :cascade do |t|
    t.bigint "import_id", null: false
    t.integer "row_number", null: false
    t.string "email"
    t.jsonb "employee_data", default: {}, null: false
    t.jsonb "error_messages", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "error_type", default: "validation_error", null: false
    t.index ["error_type"], name: "index_import_errors_on_error_type"
    t.index ["import_id", "row_number"], name: "index_import_errors_on_import_id_and_row_number"
    t.index ["import_id"], name: "index_import_errors_on_import_id"
  end

  create_table "imports", force: :cascade do |t|
    t.string "filename"
    t.integer "status", default: 0, null: false
    t.integer "total_records", default: 0, null: false
    t.integer "successful_records", default: 0, null: false
    t.integer "duplicate_records", default: 0, null: false
    t.integer "failed_records", default: 0, null: false
    t.datetime "started_at"
    t.datetime "completed_at"
    t.text "error_message"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "import_errors", "imports"
end
