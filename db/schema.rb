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

ActiveRecord::Schema[8.1].define(version: 2026_03_02_174405) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "analysis_reports", force: :cascade do |t|
    t.text "content"
    t.datetime "created_at", null: false
    t.jsonb "data"
    t.string "report_type", null: false
    t.bigint "research_query_id", null: false
    t.datetime "updated_at", null: false
    t.index ["research_query_id"], name: "index_analysis_reports_on_research_query_id"
  end

  create_table "discovered_groups", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.float "engagement_score"
    t.string "group_type"
    t.float "growth_score"
    t.integer "member_count"
    t.jsonb "metadata"
    t.string "name"
    t.bigint "research_query_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "vox_group_id", null: false
    t.index ["research_query_id"], name: "index_discovered_groups_on_research_query_id"
    t.index ["vox_group_id"], name: "index_discovered_groups_on_vox_group_id"
  end

  create_table "group_member_links", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "discovered_group_id", null: false
    t.string "engagement_level"
    t.datetime "first_seen_at"
    t.bigint "member_profile_id", null: false
    t.datetime "updated_at", null: false
    t.index ["discovered_group_id", "member_profile_id"], name: "idx_group_member_unique", unique: true
    t.index ["discovered_group_id"], name: "index_group_member_links_on_discovered_group_id"
    t.index ["member_profile_id"], name: "index_group_member_links_on_member_profile_id"
  end

  create_table "member_profiles", force: :cascade do |t|
    t.jsonb "activity_hourly"
    t.jsonb "activity_weekly"
    t.jsonb "beliefs"
    t.datetime "created_at", null: false
    t.jsonb "demographics"
    t.datetime "first_message_date"
    t.jsonb "interests"
    t.boolean "is_bot", default: false
    t.datetime "registration_date"
    t.datetime "updated_at", null: false
    t.bigint "vox_user_id", null: false
    t.index ["vox_user_id"], name: "index_member_profiles_on_vox_user_id", unique: true
  end

  create_table "messages", force: :cascade do |t|
    t.text "content"
    t.datetime "created_at", null: false
    t.bigint "discovered_group_id", null: false
    t.float "engagement_score", default: 0.0
    t.jsonb "metadata"
    t.datetime "posted_at"
    t.integer "reaction_count", default: 0
    t.integer "reply_count", default: 0
    t.datetime "updated_at", null: false
    t.bigint "vox_message_id", null: false
    t.index ["discovered_group_id"], name: "index_messages_on_discovered_group_id"
    t.index ["engagement_score"], name: "index_messages_on_engagement_score"
    t.index ["vox_message_id"], name: "index_messages_on_vox_message_id"
  end

  create_table "reactions", force: :cascade do |t|
    t.integer "count", default: 0
    t.datetime "created_at", null: false
    t.string "emoji", null: false
    t.datetime "first_reaction_at"
    t.bigint "message_id", null: false
    t.datetime "peak_reaction_at"
    t.jsonb "time_series"
    t.datetime "updated_at", null: false
    t.index ["message_id"], name: "index_reactions_on_message_id"
  end

  create_table "research_queries", force: :cascade do |t|
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.jsonb "query_params"
    t.jsonb "results_summary"
    t.integer "status", default: 0, null: false
    t.text "topic", null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "analysis_reports", "research_queries"
  add_foreign_key "discovered_groups", "research_queries"
  add_foreign_key "group_member_links", "discovered_groups"
  add_foreign_key "group_member_links", "member_profiles"
  add_foreign_key "messages", "discovered_groups"
  add_foreign_key "reactions", "messages"
end
