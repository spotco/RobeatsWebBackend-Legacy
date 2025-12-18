require_dependency 'util'
require_dependency 'redisutil'

$guild_data_version = 2

class Guild < ApplicationRecord
	# add_column :guilds, :name, :string, :default => ""
	# add_column :guilds, :icon, :string, :default => ""
	# add_column :guilds, :message, :string, :default => ""
	
	# add_column :guilds, :star_currency, :integer, :default => 0
	has_many :player_guild_membership, dependent: :destroy
	has_many :guild_week_contribution_entry, dependent: :destroy
	
	def self.guild_data_redis_key(guildid) return "guildid_data(%d)_weekid(%d)" % [guildid, get_week()] end
	def self.clear_data_from_cached(guildid) redis_del(Guild.guild_data_redis_key(guildid)) end
	def self.get_guild_data_from_cached(guildid)
		redis_key = Guild.guild_data_redis_key(guildid)
		rtv_data = redis_get_obj(redis_key)
		if !rtv_data.nil? and rtv_data[:Version] != $guild_data_version then
			rtv_data = nil
		end
		if rtv_data.nil?
			tar_guild = Guild.where(:id => guildid).first
			if tar_guild.nil? then throw "Guild.get_guild_data_from_cached(%d) not found" % [guildid] end
			guild_info = Guild.get_guild_info_from_cached(guildid)
			member_playerid_list = Guild.get_guild_playerid_list_from_cached(guildid)
			member_info = []
			member_playerid_list.each { |itr_playerid|
				member_info << PlayerGuildMembership.get_member_info_from_playerid(itr_playerid)
			}
			current_week_contribution_info = GuildWeekContributionEntry.get_guildid_week_contribution_info_from_cached(guildid, get_week())
			last_week_contribution_info = GuildWeekContributionEntry.get_guildid_week_contribution_info_from_cached(guildid, get_week()-1)
			rtv_data = {
				:Version => $guild_data_version,
				:GuildId => guildid,
				:Info => guild_info,
				:MemberInfo => member_info,
				:StarCurrency => tar_guild.star_currency,
				:CurrentWeekContributionInfo => current_week_contribution_info,
				:LastWeekContributionInfo => last_week_contribution_info,
				:BonusWeekID => tar_guild.bonus_weekid,
				:BonusFlag => tar_guild.bonus_flag,
				:RecruitmentState => tar_guild.recruitment_state
			}
			redis_set_obj(redis_key, rtv_data, 15.minutes)
		end
		return rtv_data
	end
	
	def self.get_guild_data_for_previous_week(guildid, week_id)
		#not cached on web, need to cache on game server side
		tar_guild = Guild.where(:id => guildid).first
		if tar_guild.nil? then throw "Guild.get_guild_data_from_cached(%d) not found" % [guildid] end
		guild_info = Guild.get_guild_info_from_cached(guildid)
		member_playerid_list = Guild.get_guild_playerid_list_from_cached(guildid)
		member_info = []
		member_playerid_list.each { |itr_playerid|
			member_info << PlayerGuildMembership.get_member_info_from_playerid(itr_playerid, week_id)
		}
		current_week_contribution_info = GuildWeekContributionEntry.get_guildid_week_contribution_info_from_cached(guildid, week_id)
		#don't previous week this for this operation, placeholder data
		last_week_contribution_info = current_week_contribution_info
		rtv_data = {
			:Version => $guild_data_version,
			:GuildId => guildid,
			:Info => guild_info,
			:MemberInfo => member_info,
			:StarCurrency => tar_guild.star_currency,
			:CurrentWeekContributionInfo => current_week_contribution_info,
			:LastWeekContributionInfo => last_week_contribution_info,
			:BonusWeekID => tar_guild.bonus_weekid,
			:BonusFlag => tar_guild.bonus_flag,
			:RecruitmentState => tar_guild.recruitment_state
		}
	end
	
	def self.guild_info_redis_key(guildid) return "guildid_info(%d)" % [guildid] end
	def self.clear_guild_info_from_cached(guildid) redis_del(Guild.guild_info_redis_key(guildid)) end
	def self.get_guild_info_from_cached(guildid)
		redis_key = Guild.guild_info_redis_key(guildid)
		redis_val = redis_get_obj(redis_key)
		if redis_val.nil?
			db_val = Guild.where(:id => guildid).first
			if db_val.nil? then throw "Guild.get_guild_info_from_cached(%d) not found" % [guildid] end
			redis_val = {
				:Name => db_val.name,
				:Icon => db_val.icon,
				:Message => db_val.message
			}
			redis_set_obj(redis_key, redis_val, $PARTIAL_EXPIRE_TIME)
		end
		return redis_val
	end
	
	def self.guild_playerid_list_redis_key(guildid) return "guildid_playerid_list(%d)" % [guildid] end
	def self.clear_guild_playerid_list_from_cached(guildid) redis_del(Guild.guild_playerid_list_redis_key(guildid)) end
	def self.get_guild_playerid_list_from_cached(guildid)
		redis_key = Guild.guild_playerid_list_redis_key(guildid)
		redis_val = redis_get_obj(redis_key)
		if redis_val.nil?
			db_val = PlayerGuildMembership.where(:guild_id => guildid)
			redis_val = []
			db_val.each { |itr|
				redis_val << itr.player_id
			}
			redis_set_obj(redis_key, redis_val, $PARTIAL_EXPIRE_TIME)
		end
		return redis_val
	end
end
