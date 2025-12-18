# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# Note that this schema.rb definition is the authoritative source for your
# database schema. If you need to create the application database on another
# system, you should be using db:schema:load, not running all the migrations
# from scratch. The latter is a flawed and unsustainable approach (the more migrations
# you'll amass, the slower it'll run and the greater likelihood for issues).
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema.define(version: 20250622184242) do

  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "aex_error_reports", force: :cascade do |t|
    t.integer "rbxid"
    t.string "errjson"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "player_id"
    t.index ["player_id"], name: "index_aex_error_reports_on_player_id"
  end

  create_table "artist_event_songs", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "song_database_id"
    t.bigint "artist_event_id"
    t.index ["artist_event_id"], name: "index_artist_event_songs_on_artist_event_id"
    t.index ["song_database_id", "artist_event_id"], name: "artist_event_songs_song_database_artist_event", unique: true
    t.index ["song_database_id"], name: "index_artist_event_songs_on_song_database_id"
  end

  create_table "artist_events", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "event_id", default: 0
    t.string "name", default: ""
    t.index ["event_id"], name: "index_artist_events_on_event_id", unique: true
  end

  create_table "challenge_pass_items", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "index"
    t.integer "month_id"
    t.integer "point_count"
    t.integer "reward_type"
    t.integer "reward_count"
    t.integer "reward_id"
    t.boolean "vip_required", default: false
    t.index ["month_id", "index"], name: "challenge_pass_item_month_index", unique: true
  end

  create_table "daily_mission_progresses", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "count"
    t.boolean "completed"
    t.bigint "daily_mission_id"
    t.bigint "player_id"
    t.integer "day"
    t.index ["daily_mission_id"], name: "index_daily_mission_progresses_on_daily_mission_id"
    t.index ["player_id"], name: "index_daily_mission_progresses_on_player_id"
  end

  create_table "daily_missions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "mission_id"
    t.integer "day"
    t.integer "mission_type"
    t.integer "difficulty"
    t.bigint "song_database_id"
    t.integer "count"
    t.integer "players_required"
    t.integer "reward_type"
    t.integer "reward_amount"
    t.index ["song_database_id"], name: "index_daily_missions_on_song_database_id"
  end

  create_table "dance_databases", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "dance_id", default: 0
    t.string "name", default: ""
    t.boolean "default", default: false
    t.integer "rarity", default: 0
    t.index ["dance_id"], name: "index_dance_databases_on_dance_id", unique: true
  end

  create_table "dance_shop_sales", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "day"
    t.integer "price_type"
    t.integer "price_value"
    t.integer "sale_id"
    t.bigint "dance_database_id"
    t.index ["dance_database_id"], name: "index_dance_shop_sales_on_dance_database_id"
  end

  create_table "day_events", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "day"
    t.integer "event_id", default: 0
    t.integer "param1", default: 0
    t.integer "param2", default: 0
    t.string "msg", default: ""
    t.integer "param3", default: 0
    t.index ["day", "event_id"], name: "index_day_events_on_day_and_event_id", unique: true
    t.index ["day"], name: "index_day_events_on_day"
  end

  create_table "equipment_databases", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "equipmentid"
    t.string "name"
    t.integer "slot"
    t.integer "gearpower"
    t.integer "tier"
    t.boolean "craftable", default: false
    t.index ["equipmentid"], name: "index_equipment_databases_on_equipmentid", unique: true
  end

  create_table "gear_shop_purchases", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "day"
    t.integer "count"
    t.integer "gear_shop_sale_id"
    t.integer "player_id"
    t.index ["player_id", "day"], name: "gear_shop_purchases_player_day_index"
    t.index ["player_id", "gear_shop_sale_id"], name: "gear_shop_purchases_player_saleid_index", unique: true
  end

  create_table "gear_shop_sales", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "day"
    t.integer "price_type"
    t.integer "price_value"
    t.integer "sale_id"
    t.integer "equipment_database_id"
    t.bigint "material_database_id"
    t.index ["material_database_id"], name: "index_gear_shop_sales_on_material_database_id"
  end

  create_table "guild_week_contribution_entries", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "guild_id"
    t.integer "week_id", default: 0
    t.integer "selected_color", default: 0
    t.integer "contribution_points_total", default: 0
    t.index ["guild_id", "week_id"], name: "guild_week_contribution_unique", unique: true
    t.index ["guild_id"], name: "index_guild_week_contribution_entries_on_guild_id"
    t.index ["week_id", "contribution_points_total"], name: "guild_week", order: { contribution_points_total: :desc }
    t.index ["week_id"], name: "index_guild_week_contribution_entries_on_week_id"
  end

  create_table "guilds", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "name", default: ""
    t.string "icon", default: ""
    t.string "message", default: ""
    t.integer "star_currency", default: 0
    t.integer "bonus_weekid", default: 0
    t.integer "bonus_flag", default: 0
    t.integer "recruitment_state", default: 0
    t.index ["name"], name: "guild_name"
  end

  create_table "marketplace_sales", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "player_id", null: false
    t.bigint "material_database_id", null: false
    t.integer "index", default: 0, null: false
    t.integer "count", default: 0, null: false
    t.integer "start_date", default: 0, null: false
    t.integer "price", default: 0, null: false
    t.boolean "purchased", default: false, null: false
    t.string "purchased_by", default: "", null: false
    t.index ["material_database_id"], name: "index_marketplace_sales_on_material_database_id"
    t.index ["player_id", "index"], name: "i_marketplace_sale_player_index", unique: true
    t.index ["player_id"], name: "index_marketplace_sales_on_player_id"
  end

  create_table "match_end_evt_players", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "score"
    t.bigint "player_id"
    t.bigint "match_end_evt_id"
    t.bigint "song_database_id"
    t.float "naked_score"
    t.float "accuracy"
    t.integer "perfect_time", default: 0
    t.float "avg_ms_delta", default: 0.0
    t.integer "avg_ms_delta_ct", default: 0
    t.index ["match_end_evt_id"], name: "index_match_end_evt_players_on_match_end_evt_id"
    t.index ["player_id"], name: "index_match_end_evt_players_on_player_id"
    t.index ["song_database_id"], name: "index_match_end_evt_players_on_song_database_id"
  end

  create_table "match_end_evts", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "song_database_id"
    t.bigint "server_instance_id"
    t.integer "match_end_evt_players_count", default: 0
    t.integer "num_leavers", default: 0
    t.index ["server_instance_id"], name: "index_match_end_evts_on_server_instance_id"
    t.index ["song_database_id"], name: "index_match_end_evts_on_song_database_id"
  end

  create_table "match_start_evt_players", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "connection_success"
    t.bigint "song_database_id"
    t.bigint "match_start_evt_id"
    t.bigint "player_id"
    t.index ["match_start_evt_id"], name: "index_match_start_evt_players_on_match_start_evt_id"
    t.index ["player_id"], name: "index_match_start_evt_players_on_player_id"
    t.index ["song_database_id"], name: "index_match_start_evt_players_on_song_database_id"
  end

  create_table "match_start_evts", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "connections_success"
    t.integer "connections_failure"
    t.bigint "song_database_id"
    t.bigint "server_instance_id"
    t.integer "match_start_evt_players_count", default: 0
    t.index ["server_instance_id"], name: "index_match_start_evts_on_server_instance_id"
    t.index ["song_database_id"], name: "index_match_start_evts_on_song_database_id"
  end

  create_table "material_databases", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "material_id"
    t.string "name", default: "?"
    t.integer "tier", default: 1
    t.integer "material_type", default: 1
    t.index ["material_id"], name: "index_material_databases_on_material_id", unique: true
  end

  create_table "news_entries", force: :cascade do |t|
    t.string "newsjson"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "day"
  end

  create_table "pet_databases", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "pet_id", default: 0
    t.string "name", default: ""
    t.bigint "material_database_id"
    t.integer "rarity", default: 0
    t.index ["material_database_id"], name: "index_pet_databases_on_material_database_id"
    t.index ["pet_id"], name: "index_pet_databases_on_pet_id", unique: true
  end

  create_table "player_collection_leaderboard_entries", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "category", default: 0
    t.integer "value", default: 0
    t.bigint "player_id"
    t.index ["player_id", "category"], name: "collection_leaderboard_entry_category_to_player", unique: true
    t.index ["player_id"], name: "index_player_collection_leaderboard_entries_on_player_id"
  end

  create_table "player_equipment_inventory_element_upgrades", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "index"
    t.bigint "upgrade_database_id"
    t.bigint "player_equipment_inventory_element_id"
    t.index ["player_equipment_inventory_element_id", "index"], name: "index_player_equipment_upgrades_element_id_index", unique: true
    t.index ["player_equipment_inventory_element_id"], name: "index_player_equipment_upgrades_element_id"
    t.index ["upgrade_database_id"], name: "index_player_equipment_upgrade_id"
  end

  create_table "player_equipment_inventory_elements", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "ownedid"
    t.integer "player_id"
    t.integer "equipment_database_id"
    t.integer "boost_used_count", default: 0
    t.integer "boost_used_id", default: 0
    t.integer "override_appearance_id", default: 0
    t.index ["player_id", "ownedid"], name: "equipment_player_ownedid_index", unique: true
  end

  create_table "player_equipped_dances", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "player_id"
    t.bigint "dance_database_id"
    t.index ["dance_database_id"], name: "index_player_equipped_dances_on_dance_database_id"
    t.index ["player_id", "dance_database_id"], name: "index_player_equipped_dances_on_player_id_and_dance_database_id", unique: true
    t.index ["player_id"], name: "index_player_equipped_dances_on_player_id"
  end

  create_table "player_equipped_elements", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "visible"
    t.integer "player_id"
    t.integer "player_equipment_inventory_element_id"
    t.index ["player_equipment_inventory_element_id"], name: "equipped_inventory_index", unique: true
    t.index ["player_id", "player_equipment_inventory_element_id"], name: "equipped_player_inventory_index", unique: true
    t.index ["player_id"], name: "equipped_player_index"
  end

  create_table "player_equipped_pets", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "player_id"
    t.bigint "player_owned_pet_id"
    t.integer "slot", default: 0
    t.index ["player_id", "player_owned_pet_id"], name: "index_player_equipped_pets_on_player_id_and_player_owned_pet_id", unique: true
    t.index ["player_id", "slot"], name: "index_player_equipped_pets_on_player_id_and_slot", unique: true
    t.index ["player_id"], name: "index_player_equipped_pets_on_player_id"
    t.index ["player_owned_pet_id"], name: "index_player_equipped_pets_on_player_owned_pet_id"
  end

  create_table "player_guild_membership_contributions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "player_guild_membership_id"
    t.integer "week_id", default: 0
    t.integer "contribution_points", default: 0
    t.index ["player_guild_membership_id", "week_id"], name: "player_guild_membership_week_unique", unique: true
    t.index ["player_guild_membership_id"], name: "index_guild_membership_contribution_to_membership"
  end

  create_table "player_guild_memberships", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "rank", default: 0
    t.integer "contribution_points", default: 0
    t.integer "contribution_point_month_id", default: 0
    t.bigint "player_id"
    t.bigint "guild_id"
    t.integer "joined_weekid", default: 0
    t.index ["guild_id"], name: "guild_membership_guild_id"
    t.index ["guild_id"], name: "index_player_guild_memberships_on_guild_id"
    t.index ["player_id"], name: "guild_membership_player_id", unique: true
    t.index ["player_id"], name: "index_player_guild_memberships_on_player_id"
  end

  create_table "player_loadouts", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "player_id"
    t.bigint "player_equipment_inventory_element_id"
    t.integer "loadout_id", default: 0
    t.integer "loadout_index", default: 1
    t.boolean "visible", default: true
    t.bigint "player_owned_pet_id"
    t.integer "pet_slot", default: 1
    t.index ["player_equipment_inventory_element_id"], name: "index_player_loadouts_on_player_equipment_inventory_element_id"
    t.index ["player_id", "loadout_id"], name: "loadout_player_id_loadout_id", unique: true
    t.index ["player_id"], name: "index_player_loadouts_on_player_id"
    t.index ["player_id"], name: "loadout_player_id"
    t.index ["player_owned_pet_id"], name: "index_player_loadouts_on_player_owned_pet_id"
  end

  create_table "player_login_events", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "player_id"
    t.bigint "server_instance_id"
    t.index ["player_id"], name: "index_player_login_events_on_player_id"
    t.index ["server_instance_id"], name: "index_player_login_events_on_server_instance_id"
  end

  create_table "player_owned_dances", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "player_id"
    t.bigint "dance_database_id"
    t.index ["dance_database_id"], name: "index_player_owned_dances_on_dance_database_id"
    t.index ["player_id", "dance_database_id"], name: "index_player_owned_dances_on_player_id_and_dance_database_id", unique: true
    t.index ["player_id"], name: "index_player_owned_dances_on_player_id"
  end

  create_table "player_owned_materials", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "count", default: 0
    t.bigint "material_database_id"
    t.bigint "player_id"
    t.index ["material_database_id"], name: "index_player_owned_materials_on_material_database_id"
    t.index ["player_id"], name: "index_player_owned_materials_on_player_id"
  end

  create_table "player_owned_pets", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "player_id"
    t.bigint "pet_database_id"
    t.integer "ownedid", default: 0
    t.integer "exp", default: 0
    t.integer "rank", default: 1
    t.boolean "tradeable", default: true
    t.index ["pet_database_id"], name: "index_player_owned_pets_on_pet_database_id"
    t.index ["player_id", "ownedid"], name: "index_player_owned_pets_on_player_id_and_ownedid", unique: true
    t.index ["player_id"], name: "index_player_owned_pets_on_player_id"
  end

  create_table "player_song_inventory_elements", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "count"
    t.bigint "player_id"
    t.bigint "song_database_id"
    t.index ["player_id", "song_database_id"], name: "index_song_inventory_on_player_id_and_song_database_id", unique: true
    t.index ["player_id"], name: "index_player_song_inventory_elements_on_player_id"
    t.index ["song_database_id"], name: "index_player_song_inventory_elements_on_song_database_id"
  end

  create_table "player_song_stats", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "best_score", default: 0, null: false
    t.integer "play_count", default: 0, null: false
    t.integer "best_grade", default: 0, null: false
    t.datetime "best_score_time", default: -> { "now()" }, null: false
    t.bigint "song_database_id"
    t.bigint "player_id"
    t.integer "best_naked_score", default: 0
    t.float "best_score_accuracy", default: 0.0
    t.index ["best_score"], name: "index_player_song_stats_on_best_score"
    t.index ["player_id", "song_database_id"], name: "index_player_song_stats_on_player_id_and_song_database_id", unique: true
    t.index ["player_id"], name: "index_player_song_stats_on_player_id"
    t.index ["song_database_id"], name: "index_player_song_stats_on_song_database_id"
  end

  create_table "player_titles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "player_id"
    t.bigint "title_database_id"
    t.index ["player_id", "title_database_id"], name: "index_player_titles_on_player_id_and_title_database_id", unique: true
    t.index ["player_id"], name: "index_player_titles_on_player_id"
    t.index ["title_database_id"], name: "index_player_titles_on_title_database_id"
  end

  create_table "players", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "rbxid"
    t.string "rbxname", default: "DEFAULT"
    t.integer "tutorial_stage", default: 0
    t.integer "coin_currency", default: 0
    t.integer "star_currency", default: 0
    t.integer "mission_rank", default: 0
    t.integer "matches_left", default: 0
    t.boolean "has_warning", default: false
    t.string "warning", default: ""
    t.boolean "banned", default: false
    t.integer "last_updated_day", default: 0
    t.boolean "just_left_match", default: false
    t.integer "match_leave_penalty_end_time", default: 0
    t.string "player_settings", default: ""
    t.integer "current_title_id", default: 0
    t.integer "note_basecolor1", default: 1303294
    t.integer "note_basecolor2", default: 1303294
    t.integer "note_basecolor3", default: 1303294
    t.integer "note_basecolor4", default: 1303294
    t.integer "note_fevercolor1", default: 16774239
    t.integer "note_fevercolor2", default: 16774239
    t.integer "note_fevercolor3", default: 16774239
    t.integer "note_fevercolor4", default: 16774239
    t.integer "note_fevericon", default: 0
    t.integer "vip_day", default: 0
    t.integer "challenge_pass_points", default: 0
    t.integer "challenge_pass_month", default: 0
    t.boolean "challenge_pass_month_activated", default: false
    t.integer "challenge_pass_active_tier", default: 0
    t.string "notes"
    t.integer "last_modified", default: 0
    t.integer "song_launch_claimed_id", default: 0
    t.integer "team_buff_weekid", default: 0
    t.integer "team_buff_color", default: 0
    t.integer "team_buff_level", default: 0
    t.integer "art_evt_id", default: 0
    t.integer "art_evt_points", default: 0
    t.integer "art_evt_claimed", default: 0
    t.integer "login_day_count", default: 0
    t.integer "login_day_id", default: 0
    t.integer "login_month_id", default: 0
    t.integer "team_bonus_weekid", default: 0
    t.integer "team_bonus_claimed", default: 0
    t.integer "team_contribution_cap_daily_song_mission", default: 0
    t.integer "team_contribution_cap_daily_song_mission_dayid", default: 0
    t.string "collection_info_json"
    t.integer "gear_slot_increase_level", default: 0
    t.integer "loadout_slot_increase_level", default: 0
    t.integer "cpv2_points", default: 0
    t.integer "cpv2_month_id", default: 0
    t.boolean "cpv2_month_upgrade_to_vip", default: false
    t.integer "cpv2_day_id", default: 0
    t.integer "cpv2_day_flags", default: 0
    t.integer "cpv2_week_id", default: 0
    t.integer "cpv2_week_flags", default: 0
    t.integer "cpv2_standard_claimed_tier", default: 0
    t.integer "cpv2_vip_claimed_tier", default: 0
    t.integer "mission_mp_reward_flag", default: 0
    t.integer "mission_mp_reward_day_id", default: 0
    t.index ["rbxid"], name: "index_players_on_rbxid", unique: true
  end

  create_table "report_events", force: :cascade do |t|
    t.integer "evtid"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "server_instance_id"
    t.integer "param1"
    t.integer "param2"
    t.string "errstr"
    t.index ["server_instance_id"], name: "index_report_events_on_server_instance_id"
  end

  create_table "sale_song_pack_items", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "sale_song_pack_id"
    t.bigint "song_database_id"
    t.index ["sale_song_pack_id", "song_database_id"], name: "i_song_shop_sales_item_unique", unique: true
    t.index ["sale_song_pack_id"], name: "index_sale_song_pack_items_on_sale_song_pack_id"
    t.index ["song_database_id"], name: "index_sale_song_pack_items_on_song_database_id"
  end

  create_table "sale_song_packs", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "name", default: ""
    t.string "cover_img", default: ""
    t.string "description", default: ""
    t.integer "sale_id", default: -1
    t.boolean "limited", default: false
    t.index ["sale_id"], name: "i_sale_song_pack", unique: true
  end

  create_table "server_instances", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "start_time"
    t.datetime "end_time"
    t.integer "spid"
  end

  create_table "song_databases", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "songid"
    t.string "songname"
    t.integer "difficulty"
    t.integer "audiomod"
    t.string "audiocoverimg"
    t.boolean "vip", default: false
    t.integer "priority", default: 2
    t.boolean "is_remix", default: false
    t.integer "color1", default: -1
    t.integer "color2", default: -1
    t.integer "max_score", default: 0
    t.bigint "max_score_player_song_stat_id"
    t.integer "naked_max_score", default: 0
    t.bigint "naked_max_score_player_song_stat_id"
    t.index ["max_score_player_song_stat_id"], name: "index_song_databases_on_max_score_player_song_stat_id"
    t.index ["naked_max_score_player_song_stat_id"], name: "index_song_databases_on_naked_max_score_player_song_stat_id"
  end

  create_table "song_shop_purchases", force: :cascade do |t|
    t.integer "day"
    t.integer "count"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "song_shop_sale_id"
    t.bigint "player_id"
    t.index ["player_id"], name: "index_song_shop_purchases_on_player_id"
    t.index ["song_shop_sale_id"], name: "index_song_shop_purchases_on_song_shop_sale_id"
  end

  create_table "song_shop_sales", force: :cascade do |t|
    t.integer "day"
    t.integer "price_type"
    t.integer "price_value"
    t.integer "song_key"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "song_database_id"
    t.integer "sale_id", default: 0
    t.string "sale_description"
    t.integer "sale_combo_key"
    t.string "sale_image"
    t.index ["song_database_id"], name: "index_song_shop_sales_on_song_database_id"
  end

  create_table "title_databases", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "title_id", default: 0
    t.string "name", default: ""
    t.index ["title_id"], name: "index_title_databases_on_title_id", unique: true
  end

  create_table "upgrade_databases", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "upgrade_id"
    t.string "name", default: ""
    t.index ["upgrade_id"], name: "index_upgrade_databases_on_upgrade_id", unique: true
  end

  create_table "web_npc_visits", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "visited"
    t.bigint "web_npc_id"
    t.bigint "player_id"
    t.index ["player_id"], name: "index_web_npc_visits_on_player_id"
    t.index ["web_npc_id"], name: "index_web_npc_visits_on_web_npc_id"
  end

  create_table "web_npcs", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "purchase_tier"
    t.string "unfiltered_message"
    t.string "filtered_message"
    t.boolean "approved"
    t.boolean "blocked"
    t.bigint "player_id"
    t.integer "dance_id", default: -1
    t.integer "like_count", default: 0
    t.integer "comment_count", default: 0
    t.boolean "disable_comments", default: false
    t.index ["player_id"], name: "index_web_npcs_on_player_id"
  end

  create_table "weekly_leaderboard_participations", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "player_id"
    t.bigint "weekly_leaderboard_id"
    t.integer "best_score", default: 0
    t.float "best_gearmult", default: 0.0
    t.float "best_accuracy", default: 0.0
    t.integer "best_gearpower", default: 0
    t.integer "attempts", default: 0
    t.boolean "is_valid", default: true
    t.boolean "reward_claimed", default: false
    t.index ["player_id", "weekly_leaderboard_id"], name: "w_leaderboard_participations_player_l_id", unique: true
    t.index ["player_id"], name: "index_weekly_leaderboard_participations_on_player_id"
    t.index ["weekly_leaderboard_id"], name: "index_w_leaderboard_p_on_w_leaderboard_id"
  end

  create_table "weekly_leaderboards", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "song_database_id"
    t.integer "leaderboard_id", default: 0
    t.integer "week_id", default: 0
    t.integer "entry_cost", default: 0
    t.integer "entry_cost_type", default: 0
    t.integer "weekly_leaderboard_participations_count", default: 0
    t.index ["song_database_id"], name: "index_weekly_leaderboards_on_song_database_id"
    t.index ["week_id", "leaderboard_id"], name: "w_leaderboards_week_l_id", unique: true
  end

  create_table "weekly_mission_progresses", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "count"
    t.boolean "completed"
    t.integer "week_id"
    t.bigint "weekly_mission_id"
    t.bigint "player_id"
    t.index ["player_id"], name: "index_weekly_mission_progresses_on_player_id"
    t.index ["weekly_mission_id"], name: "index_weekly_mission_progresses_on_weekly_mission_id"
  end

  create_table "weekly_missions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "mission_id"
    t.integer "week_id"
    t.integer "mission_type"
    t.integer "difficulty"
    t.bigint "song_database_id"
    t.integer "count"
    t.integer "players_required"
    t.integer "reward_type"
    t.integer "reward_amount"
    t.index ["song_database_id"], name: "index_weekly_missions_on_song_database_id"
  end

  add_foreign_key "aex_error_reports", "players"
  add_foreign_key "artist_event_songs", "artist_events"
  add_foreign_key "artist_event_songs", "song_databases"
  add_foreign_key "daily_mission_progresses", "daily_missions"
  add_foreign_key "daily_mission_progresses", "players"
  add_foreign_key "daily_missions", "song_databases"
  add_foreign_key "dance_shop_sales", "dance_databases"
  add_foreign_key "gear_shop_sales", "material_databases"
  add_foreign_key "guild_week_contribution_entries", "guilds"
  add_foreign_key "marketplace_sales", "material_databases"
  add_foreign_key "marketplace_sales", "players"
  add_foreign_key "match_end_evt_players", "match_end_evts"
  add_foreign_key "match_end_evt_players", "players"
  add_foreign_key "match_end_evt_players", "song_databases"
  add_foreign_key "match_end_evts", "server_instances"
  add_foreign_key "match_end_evts", "song_databases"
  add_foreign_key "match_start_evt_players", "match_start_evts"
  add_foreign_key "match_start_evt_players", "players"
  add_foreign_key "match_start_evt_players", "song_databases"
  add_foreign_key "match_start_evts", "server_instances"
  add_foreign_key "match_start_evts", "song_databases"
  add_foreign_key "pet_databases", "material_databases"
  add_foreign_key "player_collection_leaderboard_entries", "players"
  add_foreign_key "player_equipment_inventory_element_upgrades", "player_equipment_inventory_elements"
  add_foreign_key "player_equipment_inventory_element_upgrades", "upgrade_databases"
  add_foreign_key "player_equipped_dances", "dance_databases"
  add_foreign_key "player_equipped_dances", "players"
  add_foreign_key "player_equipped_pets", "player_owned_pets"
  add_foreign_key "player_equipped_pets", "players"
  add_foreign_key "player_guild_membership_contributions", "player_guild_memberships"
  add_foreign_key "player_guild_memberships", "guilds"
  add_foreign_key "player_guild_memberships", "players"
  add_foreign_key "player_loadouts", "player_equipment_inventory_elements"
  add_foreign_key "player_loadouts", "player_owned_pets"
  add_foreign_key "player_loadouts", "players"
  add_foreign_key "player_login_events", "players"
  add_foreign_key "player_login_events", "server_instances"
  add_foreign_key "player_owned_dances", "dance_databases"
  add_foreign_key "player_owned_dances", "players"
  add_foreign_key "player_owned_materials", "material_databases"
  add_foreign_key "player_owned_materials", "players"
  add_foreign_key "player_owned_pets", "pet_databases"
  add_foreign_key "player_owned_pets", "players"
  add_foreign_key "player_song_inventory_elements", "players"
  add_foreign_key "player_song_inventory_elements", "song_databases"
  add_foreign_key "player_song_stats", "players"
  add_foreign_key "player_song_stats", "song_databases"
  add_foreign_key "player_titles", "players"
  add_foreign_key "player_titles", "title_databases"
  add_foreign_key "report_events", "server_instances"
  add_foreign_key "sale_song_pack_items", "sale_song_packs"
  add_foreign_key "sale_song_pack_items", "song_databases"
  add_foreign_key "song_databases", "player_song_stats", column: "max_score_player_song_stat_id"
  add_foreign_key "song_databases", "player_song_stats", column: "naked_max_score_player_song_stat_id"
  add_foreign_key "song_shop_purchases", "players"
  add_foreign_key "song_shop_purchases", "song_shop_sales"
  add_foreign_key "song_shop_sales", "song_databases"
  add_foreign_key "web_npc_visits", "players"
  add_foreign_key "web_npc_visits", "web_npcs"
  add_foreign_key "web_npcs", "players"
  add_foreign_key "weekly_leaderboard_participations", "players"
  add_foreign_key "weekly_leaderboard_participations", "weekly_leaderboards"
  add_foreign_key "weekly_leaderboards", "song_databases"
  add_foreign_key "weekly_mission_progresses", "players"
  add_foreign_key "weekly_mission_progresses", "weekly_missions"
  add_foreign_key "weekly_missions", "song_databases"
end
