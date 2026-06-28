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

ActiveRecord::Schema[8.1].define(version: 2024_06_25_000009) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "brand_audits", force: :cascade do |t|
    t.text "body_text"
    t.bigint "brand_id", null: false
    t.bigint "brand_url_id"
    t.string "crawled_address"
    t.datetime "crawled_at"
    t.datetime "created_at", null: false
    t.jsonb "headings", default: {}
    t.text "meta_description"
    t.string "page_title"
    t.jsonb "schema_markup", default: []
    t.datetime "updated_at", null: false
    t.index ["brand_id"], name: "index_brand_audits_on_brand_id"
    t.index ["brand_url_id"], name: "index_brand_audits_on_brand_url_id"
  end

  create_table "brand_urls", force: :cascade do |t|
    t.string "address", null: false
    t.bigint "brand_id", null: false
    t.string "crawl_status", default: "pending", null: false
    t.datetime "created_at", null: false
    t.boolean "is_primary", default: false, null: false
    t.string "label"
    t.text "last_error"
    t.datetime "updated_at", null: false
    t.string "url_type", default: "other", null: false
    t.index ["brand_id", "address"], name: "index_brand_urls_on_brand_id_and_address", unique: true
    t.index ["brand_id"], name: "index_brand_urls_on_brand_id"
    t.index ["brand_id"], name: "index_brand_urls_primary_per_brand", unique: true, where: "(is_primary = true)"
  end

  create_table "brands", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "geo_score", default: 0
    t.string "name", null: false
    t.string "status", default: "pending"
    t.datetime "updated_at", null: false
    t.string "url", null: false
  end

  create_table "personas", force: :cascade do |t|
    t.string "age_range"
    t.bigint "brand_id", null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.text "interests"
    t.string "name"
    t.datetime "updated_at", null: false
    t.index ["brand_id"], name: "index_personas_on_brand_id"
  end

  create_table "recommendations", force: :cascade do |t|
    t.bigint "brand_id", null: false
    t.string "category"
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "priority"
    t.string "status", default: "pending"
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["brand_id"], name: "index_recommendations_on_brand_id"
  end

  create_table "simulation_jobs", force: :cascade do |t|
    t.bigint "brand_id", null: false
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.integer "geo_score", default: 0
    t.datetime "started_at"
    t.string "status", default: "pending"
    t.datetime "updated_at", null: false
    t.index ["brand_id"], name: "index_simulation_jobs_on_brand_id"
  end

  create_table "simulation_results", force: :cascade do |t|
    t.boolean "cited", default: false
    t.jsonb "conversation", default: []
    t.datetime "created_at", null: false
    t.text "final_response"
    t.string "llm_provider", default: "groq"
    t.integer "mention_count", default: 0
    t.bigint "persona_id", null: false
    t.string "sentiment", default: "neutral"
    t.bigint "simulation_job_id", null: false
    t.bigint "topic_id", null: false
    t.datetime "updated_at", null: false
    t.integer "visibility_score", default: 0
    t.index ["persona_id"], name: "index_simulation_results_on_persona_id"
    t.index ["simulation_job_id"], name: "index_simulation_results_on_simulation_job_id"
    t.index ["topic_id"], name: "index_simulation_results_on_topic_id"
  end

  create_table "topics", force: :cascade do |t|
    t.bigint "brand_id", null: false
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
    t.index ["brand_id"], name: "index_topics_on_brand_id"
  end

  add_foreign_key "brand_audits", "brand_urls", on_delete: :nullify
  add_foreign_key "brand_audits", "brands"
  add_foreign_key "brand_urls", "brands"
  add_foreign_key "personas", "brands"
  add_foreign_key "recommendations", "brands"
  add_foreign_key "simulation_jobs", "brands"
  add_foreign_key "simulation_results", "personas"
  add_foreign_key "simulation_results", "simulation_jobs"
  add_foreign_key "simulation_results", "topics"
  add_foreign_key "topics", "brands"
end
