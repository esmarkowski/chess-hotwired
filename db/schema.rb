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

ActiveRecord::Schema[8.1].define(version: 2026_01_15_120000) do
  create_table "fork_requests", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "forked_game_id"
    t.integer "opponent_id", null: false
    t.integer "requester_id", null: false
    t.text "source_fen"
    t.integer "source_game_id", null: false
    t.integer "source_move_record_id", null: false
    t.string "status", default: "pending", null: false
    t.datetime "updated_at", null: false
    t.index ["forked_game_id"], name: "index_fork_requests_on_forked_game_id"
    t.index ["opponent_id"], name: "index_fork_requests_on_opponent_id"
    t.index ["requester_id"], name: "index_fork_requests_on_requester_id"
    t.index ["source_game_id", "source_move_record_id", "requester_id", "opponent_id", "status"], name: "index_fork_requests_on_source_and_players_and_status", unique: true
    t.index ["source_game_id"], name: "index_fork_requests_on_source_game_id"
    t.index ["source_move_record_id"], name: "index_fork_requests_on_source_move_record_id"
    t.index ["status"], name: "index_fork_requests_on_status"
  end

  create_table "games", force: :cascade do |t|
    t.integer "black_user_id"
    t.datetime "created_at", null: false
    t.text "fen", null: false
    t.integer "lock_version", default: 0, null: false
    t.string "mode", default: "multiplayer", null: false
    t.integer "resigned_by_user_id"
    t.string "result"
    t.string "share_hash"
    t.string "status", default: "active", null: false
    t.datetime "updated_at", null: false
    t.integer "white_user_id", null: false
    t.index ["black_user_id", "status"], name: "index_games_on_black_user_id_and_status"
    t.index ["black_user_id"], name: "index_games_on_black_user_id"
    t.index ["mode"], name: "index_games_on_mode"
    t.index ["resigned_by_user_id"], name: "index_games_on_resigned_by_user_id"
    t.index ["share_hash"], name: "index_games_on_share_hash", unique: true
    t.index ["status"], name: "index_games_on_status"
    t.index ["white_user_id", "status"], name: "index_games_on_white_user_id_and_status"
    t.index ["white_user_id"], name: "index_games_on_white_user_id"
  end

  create_table "move_records", force: :cascade do |t|
    t.string "captured_piece"
    t.string "castling_side"
    t.datetime "created_at", null: false
    t.text "fen_after", null: false
    t.integer "game_id", null: false
    t.boolean "is_check", default: false, null: false
    t.boolean "is_checkmate", default: false, null: false
    t.boolean "is_en_passant", default: false, null: false
    t.boolean "is_stalemate", default: false, null: false
    t.string "piece"
    t.integer "ply", null: false
    t.string "uci", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["game_id", "ply"], name: "index_move_records_on_game_id_and_ply", unique: true
    t.index ["game_id"], name: "index_move_records_on_game_id"
    t.index ["user_id"], name: "index_move_records_on_user_id"
  end

  create_table "sound_events", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "description"
    t.decimal "duration", precision: 10, scale: 3, null: false
    t.string "name", null: false
    t.decimal "start_time", precision: 10, scale: 3, null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_sound_events_on_name", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "fork_requests", "games", column: "forked_game_id"
  add_foreign_key "fork_requests", "games", column: "source_game_id"
  add_foreign_key "fork_requests", "move_records", column: "source_move_record_id"
  add_foreign_key "fork_requests", "users", column: "opponent_id"
  add_foreign_key "fork_requests", "users", column: "requester_id"
  add_foreign_key "games", "users", column: "black_user_id"
  add_foreign_key "games", "users", column: "resigned_by_user_id"
  add_foreign_key "games", "users", column: "white_user_id"
  add_foreign_key "move_records", "games"
  add_foreign_key "move_records", "users"
end
