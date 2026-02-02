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

ActiveRecord::Schema[7.2].define(version: 2026_01_14_000003) do
  create_table "claims", force: :cascade do |t|
    t.integer "game_id", null: false
    t.integer "player_id", null: false
    t.integer "role_type", null: false
    t.integer "day_number"
    t.text "memo"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "role_setting_id"
    t.index ["game_id", "player_id"], name: "index_claims_on_game_id_and_player_id"
    t.index ["game_id"], name: "index_claims_on_game_id"
    t.index ["player_id"], name: "index_claims_on_player_id"
    t.index ["role_setting_id"], name: "index_claims_on_role_setting_id"
  end

  create_table "days", force: :cascade do |t|
    t.integer "game_id", null: false
    t.integer "number", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["game_id", "number"], name: "index_days_on_game_id_and_number", unique: true
    t.index ["game_id"], name: "index_days_on_game_id"
  end

  create_table "events", force: :cascade do |t|
    t.integer "game_id", null: false
    t.integer "day_id", null: false
    t.integer "event_type", null: false
    t.integer "player_id"
    t.text "note"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "gj", default: false, null: false
    t.index ["day_id"], name: "index_events_on_day_id"
    t.index ["game_id", "event_type"], name: "index_events_on_game_id_and_event_type"
    t.index ["game_id"], name: "index_events_on_game_id"
    t.index ["player_id"], name: "index_events_on_player_id"
  end

  create_table "games", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "title"
    t.text "rule_memo"
    t.integer "current_day_number", default: 1, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "allow_consecutive_guard", default: false, null: false
    t.boolean "allow_no_bite", default: false, null: false
    t.boolean "allow_self_bite", default: false, null: false
    t.index ["user_id"], name: "index_games_on_user_id"
  end

  create_table "judge_results", force: :cascade do |t|
    t.integer "game_id", null: false
    t.integer "day_id", null: false
    t.integer "judge_type", null: false
    t.integer "actor_player_id", null: false
    t.integer "target_player_id", null: false
    t.integer "result"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "role_setting_id"
    t.string "result_text"
    t.index ["actor_player_id"], name: "index_judge_results_on_actor_player_id"
    t.index ["day_id"], name: "index_judge_results_on_day_id"
    t.index ["game_id", "judge_type"], name: "index_judge_results_on_game_id_and_judge_type"
    t.index ["game_id"], name: "index_judge_results_on_game_id"
    t.index ["role_setting_id"], name: "index_judge_results_on_role_setting_id"
    t.index ["target_player_id"], name: "index_judge_results_on_target_player_id"
  end

  create_table "layout_templates", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "name", null: false
    t.boolean "is_default", default: false, null: false
    t.integer "max_players", null: false
    t.json "config_json", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_layout_templates_on_user_id"
  end

  create_table "notes", force: :cascade do |t|
    t.integer "game_id", null: false
    t.integer "kind", null: false
    t.integer "player_id"
    t.text "body", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["game_id"], name: "index_notes_on_game_id"
    t.index ["player_id"], name: "index_notes_on_player_id"
  end

  create_table "players", force: :cascade do |t|
    t.integer "game_id", null: false
    t.integer "number", null: false
    t.string "name"
    t.string "color"
    t.integer "position", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "role_definition_id"
    t.index ["game_id", "number"], name: "index_players_on_game_id_and_number", unique: true
    t.index ["game_id", "position"], name: "index_players_on_game_id_and_position"
    t.index ["game_id"], name: "index_players_on_game_id"
    t.index ["role_definition_id"], name: "index_players_on_role_definition_id"
  end

  create_table "role_definitions", force: :cascade do |t|
    t.integer "game_id", null: false
    t.string "name", null: false
    t.string "alignment", null: false
    t.string "judge_result", null: false
    t.integer "slots", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "counts_as_wolf", default: false, null: false
    t.index ["game_id"], name: "index_role_definitions_on_game_id"
  end

  create_table "role_settings", force: :cascade do |t|
    t.integer "game_id", null: false
    t.string "role_type", null: false
    t.integer "slots", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "name"
    t.json "result_options", default: [], null: false
    t.boolean "is_group", default: false, null: false
    t.index ["game_id", "role_type"], name: "index_role_settings_on_game_id_and_role_type"
    t.index ["game_id"], name: "index_role_settings_on_game_id"
  end

  create_table "share_tokens", force: :cascade do |t|
    t.integer "game_id", null: false
    t.string "token", null: false
    t.integer "token_type", null: false
    t.integer "layout_template_id"
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["game_id", "token_type"], name: "index_share_tokens_on_game_id_and_token_type"
    t.index ["game_id"], name: "index_share_tokens_on_game_id"
    t.index ["layout_template_id"], name: "index_share_tokens_on_layout_template_id"
    t.index ["token"], name: "index_share_tokens_on_token", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "name"
    t.string "token", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["token"], name: "index_users_on_token", unique: true
  end

  add_foreign_key "claims", "games"
  add_foreign_key "claims", "players"
  add_foreign_key "claims", "role_settings"
  add_foreign_key "days", "games"
  add_foreign_key "events", "days"
  add_foreign_key "events", "games"
  add_foreign_key "events", "players"
  add_foreign_key "games", "users"
  add_foreign_key "judge_results", "days"
  add_foreign_key "judge_results", "games"
  add_foreign_key "judge_results", "players", column: "actor_player_id"
  add_foreign_key "judge_results", "players", column: "target_player_id"
  add_foreign_key "judge_results", "role_settings"
  add_foreign_key "layout_templates", "users"
  add_foreign_key "notes", "games"
  add_foreign_key "notes", "players"
  add_foreign_key "players", "games"
  add_foreign_key "players", "role_definitions"
  add_foreign_key "role_definitions", "games"
  add_foreign_key "role_settings", "games"
  add_foreign_key "share_tokens", "games"
  add_foreign_key "share_tokens", "layout_templates"
end
