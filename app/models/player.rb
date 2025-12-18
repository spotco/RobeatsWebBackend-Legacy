require_dependency 'util'
require_dependency 'redisutil'

class Player < ApplicationRecord
	include AttrAccessorWithDefault

	# :rbxid,
	# :rbxname,
	# :tutorial_stage,
	# :coin_currency,
	# :star_currency
	# :last_updated_day

	# :mission_rank

	# :matches_left
	# :has_warning
	# :warning
	# :banned

	# :just_left_match
	# :match_leave_penalty_end_time
	
	# :player_settings
	
	# :current_title_id
	
	# :note_basecolor1, :note_basecolor2, :note_basecolor3, :note_basecolor4
	# :note_fevercolor1, :note_fevercolor2, :note_fevercolor3, :note_fevercolor4
	# :note_fevericon
	
	# :last_modified
	# :song_launch_claimed_id
	
	# add_column :players, :team_buff_weekid, :integer, :default => 0
	# add_column :players, :team_buff_color, :integer, :default => 0
	# add_column :players, :team_buff_level, :integer, :default => 0
	
	# add_column :players, :art_evt_id, :integer, :default => 0
	# add_column :players, :art_evt_points, :integer, :default => 0
	# add_column :players, :art_evt_claimed, :integer, :default => 0
	
	# add_column :players, :login_day_count, :integer, :default => 0
	# add_column :players, :login_day_id, :integer, :default => 0
	# add_column :players, :login_month_id, :integer, :default => 0

	# add_column :players, :team_contribution_cap_daily_song_mission, :integer, :default => 0
	# add_column :players, :team_contribution_cap_daily_song_mission_dayid, :integer, :default => 0
	
	# add_column :players, t.string :collection_info_json
	
	# add_column :players, :gear_slot_increase_level, :integer, :default => 0
	# add_column :players, :loadout_slot_increase_level, :integer, :default => 0
	
	# t.integer :cpv2_points
	# t.integer :cpv2_month_id
	# t.boolean :cpv2_month_upgrade_to_vip
	# t.integer :cpv2_day_id
	# t.integer :cpv2_day_flags
	# t.integer :cpv2_week_id
	# t.integer :cpv2_week_flags
	# t.integer :cpv2_standard_claimed_tier
	# t.integer :cpv2_vip_claimed_tier
	
	# t.integer :mission_mp_reward_flag
	# t.integer :mission_mp_reward_day_id
	
	validates_uniqueness_of :rbxid

	has_many :player_song_inventory_elements, dependent: :destroy
	has_many :player_login_events, dependent: :destroy

	has_many :match_start_evt_player, dependent: :destroy
	has_many :match_end_evt_player, dependent: :destroy
	has_many :web_npcs, dependent: :destroy
	
	has_many :song_shop_purchases, dependent: :destroy
	
	has_many :player_equipment_inventory_elements, dependent: :destroy
	has_many :player_equipped_elements, dependent: :destroy

	has_many :daily_mission_progresses, dependent: :destroy
	has_many :player_owned_materials, dependent: :destroy
	
	has_many :player_titles, dependent: :destroy
	
	has_many :player_owned_dances, dependent: :destroy
	has_many :player_equipped_dances, dependent: :destroy
	
	has_many :marketplace_sales, dependent: :destroy
	
	has_many :player_loadouts, dependent: :destroy
	
	has_one :player_guild_membership, dependent: :destroy
	
	has_many :player_owned_pets, dependent: :destroy
	has_many :player_equipped_pets, dependent: :destroy

	def self.get_create_player(rbxid)
		if rbxid == nil
			throw "Player.get_create_player rbxid must be non-nil"
		end

		tar_player = Player.where(:rbxid => rbxid).first
		return tar_player if !tar_player.nil?

		begin
			Player.transaction do
			tar_player = Player.find_or_create_by(:rbxid => rbxid)
					tar_player.lock!
					if tar_player.last_updated_day == 0
						tar_player.last_updated_day = get_day_id()
					end
			tar_player.save!
		end
		rescue
			retry
		end
		return tar_player
	end

	def self._rbxid_to_playerid_cache_key(rbxid) return "RbxId(%d)_PlayerId" % [rbxid] end
	def self.player_rbxid_to_playerid(rbxid)
		rtv = redis_get(Player._rbxid_to_playerid_cache_key(rbxid))
		return rtv.to_i if !rtv.nil?
		tar_player = Player.where(:rbxid => rbxid).first
		return -99999 if tar_player.nil?
		redis_set(Player._rbxid_to_playerid_cache_key(rbxid), tar_player.id)
		return tar_player.id
	end
	
	def self._playerid_to_rbxid_cache_key(playerid) return "PlayerId(%d)_RbxId" % [playerid] end
	def self.playerid_to_rbxid(playerid)
		rtv = redis_get(Player._playerid_to_rbxid_cache_key(playerid))
		return rtv.to_i if !rtv.nil?
		tar_player = Player.where(:id => playerid).first
		return -99999 if tar_player.nil?
		redis_set(Player._playerid_to_rbxid_cache_key(playerid),tar_player.rbxid)
		return tar_player.rbxid
	end

end
