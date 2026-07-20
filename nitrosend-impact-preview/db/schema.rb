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

ActiveRecord::Schema[8.0].define(version: 2025_07_20_000001) do
  create_table "campaign_flows", force: :cascade do |t|
    t.string "name", null: false
    t.string "status", default: "live", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "contact_enrollments", force: :cascade do |t|
    t.integer "campaign_flow_id", null: false
    t.integer "flow_step_id", null: false
    t.string "external_contact_id", null: false
    t.string "status", default: "active", null: false
    t.datetime "entered_step_at"
    t.datetime "scheduled_send_at"
    t.datetime "last_message_sent_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["campaign_flow_id", "external_contact_id"], name: "index_enrollments_on_flow_and_external_contact", unique: true
    t.index ["campaign_flow_id"], name: "index_contact_enrollments_on_campaign_flow_id"
    t.index ["flow_step_id"], name: "index_contact_enrollments_on_flow_step_id"
  end

  create_table "flow_steps", force: :cascade do |t|
    t.integer "campaign_flow_id", null: false
    t.string "name", null: false
    t.integer "position", null: false
    t.integer "delay_hours", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["campaign_flow_id", "position"], name: "index_flow_steps_on_campaign_flow_id_and_position", unique: true
    t.index ["campaign_flow_id"], name: "index_flow_steps_on_campaign_flow_id"
  end

  create_table "impact_decisions", force: :cascade do |t|
    t.integer "impact_preview_id", null: false
    t.string "choice", null: false
    t.boolean "risk_acknowledged", default: false, null: false
    t.string "actor"
    t.text "note"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["impact_preview_id"], name: "index_impact_decisions_on_impact_preview_id", unique: true
  end

  create_table "impact_previews", force: :cascade do |t|
    t.integer "flow_step_id", null: false
    t.integer "original_delay_hours", null: false
    t.integer "proposed_delay_hours", null: false
    t.integer "contacts_affected", default: 0, null: false
    t.integer "possible_double_sends", default: 0, null: false
    t.integer "contacts_past_step", default: 0, null: false
    t.integer "contacts_restarted", default: 0, null: false
    t.string "risk_level", null: false
    t.string "status", default: "pending", null: false
    t.datetime "calculated_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["flow_step_id"], name: "index_impact_previews_on_flow_step_id"
  end

  add_foreign_key "contact_enrollments", "campaign_flows"
  add_foreign_key "contact_enrollments", "flow_steps"
  add_foreign_key "flow_steps", "campaign_flows"
  add_foreign_key "impact_decisions", "impact_previews"
  add_foreign_key "impact_previews", "flow_steps"
end
