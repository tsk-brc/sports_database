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

ActiveRecord::Schema[8.0].define(version: 2025_06_27_062336) do
  create_table "daily_records", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "player_id", null: false
    t.bigint "team_id", null: false
    t.bigint "sport_id", null: false
    t.date "game_date", null: false
    t.json "stats", null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["game_date"], name: "index_daily_records_on_game_date"
    t.index ["player_id", "team_id", "sport_id", "game_date"], name: "index_daily_records_on_player_team_sport_date", unique: true
    t.index ["player_id"], name: "index_daily_records_on_player_id"
    t.index ["sport_id", "game_date", "player_id"], name: "index_daily_records_on_sport_date_player"
    t.index ["sport_id", "game_date"], name: "index_daily_records_on_sport_id_and_game_date"
    t.index ["sport_id"], name: "index_daily_records_on_sport_id"
    t.index ["team_id"], name: "index_daily_records_on_team_id"
  end

  create_table "player_teams", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "player_id", null: false
    t.bigint "team_id", null: false
    t.date "start_date", null: false
    t.date "end_date"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["end_date"], name: "index_player_teams_on_end_date"
    t.index ["player_id", "end_date", "start_date"], name: "index_player_teams_on_player_dates_tennis"
    t.index ["player_id", "start_date", "end_date"], name: "index_player_teams_on_player_and_dates"
    t.index ["player_id", "team_id", "start_date"], name: "index_player_teams_on_player_id_and_team_id_and_start_date", unique: true
    t.index ["player_id"], name: "index_player_teams_on_player_id"
    t.index ["start_date"], name: "index_player_teams_on_start_date"
    t.index ["team_id"], name: "index_player_teams_on_team_id"
  end

  create_table "players", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "name", null: false
    t.string "position", null: false
    t.date "birth_date", null: false
    t.integer "height"
    t.integer "weight"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "sport_id", default: 1, null: false
    t.string "player_identifier"
    t.index ["name", "sport_id", "player_identifier"], name: "index_players_on_name_and_sport_id_and_player_identifier", unique: true
    t.index ["name"], name: "index_players_on_name"
    t.index ["player_identifier"], name: "index_players_on_player_identifier"
    t.index ["position"], name: "index_players_on_position"
    t.index ["sport_id", "name"], name: "index_players_on_sport_id_and_name", unique: true
    t.index ["sport_id", "name"], name: "index_players_on_sport_name_tennis"
    t.index ["sport_id"], name: "index_players_on_sport_id"
  end

  create_table "sports", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "name", null: false
    t.string "code", null: false
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_sports_on_code", unique: true
    t.index ["name"], name: "index_sports_on_name", unique: true
  end

  create_table "teams", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "name", null: false
    t.string "league", null: false
    t.integer "founded_year"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "sport_id", default: 1, null: false
    t.string "conference"
    t.string "division"
    t.index ["league", "name"], name: "index_teams_on_league_and_name", unique: true
    t.index ["league"], name: "index_teams_on_league"
    t.index ["name"], name: "index_teams_on_name"
    t.index ["sport_id", "name"], name: "index_teams_on_sport_id_and_name", unique: true
    t.index ["sport_id"], name: "index_teams_on_sport_id"
  end

  create_table "yearly_records", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "player_id", null: false
    t.bigint "team_id", null: false
    t.bigint "sport_id", null: false
    t.integer "year", null: false
    t.integer "games_played"
    t.json "stats", null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["player_id", "team_id", "sport_id", "year"], name: "index_yearly_records_on_player_team_sport_year", unique: true
    t.index ["player_id"], name: "index_yearly_records_on_player_id"
    t.index ["sport_id", "year", "player_id"], name: "index_yearly_records_on_sport_year_player"
    t.index ["sport_id", "year"], name: "index_yearly_records_on_sport_id_and_year"
    t.index ["sport_id"], name: "index_yearly_records_on_sport_id"
    t.index ["team_id"], name: "index_yearly_records_on_team_id"
    t.index ["year"], name: "index_yearly_records_on_year"
  end

  add_foreign_key "daily_records", "players"
  add_foreign_key "daily_records", "sports"
  add_foreign_key "daily_records", "teams"
  add_foreign_key "player_teams", "players"
  add_foreign_key "player_teams", "teams"
  add_foreign_key "players", "sports"
  add_foreign_key "teams", "sports"
  add_foreign_key "yearly_records", "players"
  add_foreign_key "yearly_records", "sports"
  add_foreign_key "yearly_records", "teams"
end
