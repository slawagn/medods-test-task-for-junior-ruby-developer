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

ActiveRecord::Schema[8.1].define(version: 2026_05_18_173505) do
  create_table "tags", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["title"], name: "index_tags_on_title", unique: true
  end

  create_table "tags_tasks", id: false, force: :cascade do |t|
    t.integer "tag_id", null: false
    t.integer "task_id", null: false
    t.index ["tag_id", "task_id"], name: "index_tags_tasks_on_tag_id_and_task_id"
    t.index ["task_id", "tag_id"], name: "index_tags_tasks_on_task_id_and_tag_id"
  end

  create_table "task_instances", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.date "date", null: false
    t.integer "db_task_id", null: false
    t.integer "status", null: false
    t.datetime "updated_at", null: false
    t.index ["date"], name: "index_task_instances_on_date"
    t.index ["db_task_id"], name: "index_task_instances_on_db_task_id"
  end

  create_table "tasks", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "description", null: false
    t.string "recurrence_pattern", null: false
    t.integer "recurrence_type", null: false
    t.time "scheduled_at", null: false
    t.date "spans_since", null: false
    t.date "spans_upto", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
  end
end
