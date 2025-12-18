require_dependency 'util'
require_dependency 'redisutil'

$member_info_version = 2

class PlayerGuildMembership < ApplicationRecord
	# add_column :player_guild_memberships, :rank, :integer, :default => 0
	# add_column :player_guild_memberships, :contribution_points, :integer, :default => 0
	# add_column :player_guild_memberships, :contribution_point_month_id, :integer, :default => 0
	# add_reference :player_guild_memberships, :player, foreign_key: true
	# add_reference :player_guild_memberships, :guild, foreign_key: true
	# add_index :player_guild_memberships, [:player_id], unique: true, :name => "guild_membership_player_id"
	# add_index :player_guild_memberships, [:guild_id], :name => "guild_membership_guild_id"
	
	# add_column :player_guild_memberships, :joined_weekid, :integer, :default => 0
	belongs_to :player
	belongs_to :guild
	
	has_many :player_guild_membership_contribution, dependent: :destroy
	
	def self.member_info_redis_key(playerid) return "guild_member_info_playerid(%d)_currentweek(%d)" % [playerid, get_week()] end
	def self.clear_member_info_from_cached(playerid) redis_del(PlayerGuildMembership.member_info_redis_key(playerid)) end
	def self.get_member_info_from_playerid(playerid, week_id = get_week())
		#MAKE SURE THIS IS Player.id!!! (not PlayerGuildMembership.id)
		redis_key = PlayerGuildMembership.member_info_redis_key(playerid)
		rtv_data = redis_get_obj(redis_key)
		if !rtv_data.nil? and rtv_data[:Version] != $member_info_version then
			rtv_data = nil
		end
		if rtv_data.nil?
			tar_player = Player.where(:id => playerid).first
			db_val = PlayerGuildMembership.where(:player_id => playerid).first
			if db_val.nil? or tar_player.nil? then throw "PlayerGuildMembership.get_member_info_from_playerid(%d) not found" % [playerid] end
			
			current_weekly_contribution = PlayerGuildMembershipContribution.where(:player_guild_membership_id => db_val.id, :week_id => week_id).first
			last_weekly_contribution = PlayerGuildMembershipContribution.where(:player_guild_membership_id => db_val.id, :week_id => week_id - 1).first
			
			rtv_data = {
				:Version => $member_info_version,
				:RbxId => tar_player.rbxid,
				:Name => tar_player.rbxname,
				:Rank => db_val.rank,
				:JoinedWeek => db_val.joined_weekid,
				:CurrentWeekContribution => current_weekly_contribution.nil? ? 0 : current_weekly_contribution.contribution_points,
				:LastWeekContribution => last_weekly_contribution.nil? ? 0 : last_weekly_contribution.contribution_points
			}
			redis_set_obj(redis_key, rtv_data, $PARTIAL_EXPIRE_TIME)
		end
		return rtv_data
	end
end