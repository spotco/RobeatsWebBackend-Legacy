require_dependency 'util'
require_dependency 'guildutil'
require_dependency 'redisutil'

$ID_DOES_NOT_EXIST = -1

class PlayerGuildMembershipContribution < ApplicationRecord
	# add_reference :player_guild_membership_contributions, :player_guild_membership, foreign_key: true, index: { name: 'index_guild_membership_contribution_to_membership' }
	# add_column :player_guild_membership_contributions, :week_id, :integer, :default => 0
	# add_column :player_guild_membership_contributions, :contribution_points, :integer, :default => 0
	# add_index :player_guild_membership_contributions, [:player_guild_membership_id,:week_id], unique: true, :name => "player_guild_membership_week_unique"

	belongs_to :player_guild_membership
	
	def self.id_from_rbxid_weekid_redis_key(rbxid,weekid) return "player_guild_membership_contribution_id_rbxid(%d)_weekid(%d)" % [rbxid,weekid,get_week()] end
	def self.clear_id_from_rbxid_weekid(rbxid,weekid) redis_del(PlayerGuildMembershipContribution.id_from_rbxid_weekid_redis_key(rbxid, weekid)) end
	def self.get_from_rbxid_weekid(rbxid, weekid)
		id_redis_key = PlayerGuildMembershipContribution.id_from_rbxid_weekid_redis_key(rbxid, weekid)
		tar_id = redis_get(id_redis_key)
		if tar_id.nil? then
			tar_id = $ID_DOES_NOT_EXIST
			playerid = Player.player_rbxid_to_playerid(rbxid)
			tar_membership = PlayerGuildMembership.where(:player_id => playerid).first
			if !tar_membership.nil? then
				tar_contribution = PlayerGuildMembershipContribution.where(:player_guild_membership_id => tar_membership.id, :week_id => weekid).first
				if tar_contribution.nil? then
					tar_contribution = PlayerGuildMembershipContribution.new()
					tar_contribution.player_guild_membership_id = tar_membership.id
					tar_contribution.week_id = weekid
					tar_contribution.contribution_points = 0
					if !tar_contribution.valid?
						throw tar_contribution.errors.full_messages
					end
					tar_contribution.save!
				end
					
				if !tar_contribution.nil? then
					tar_id = tar_contribution.id
				end
			end
			redis_set(id_redis_key,tar_id,1.week)
		end
		tar_id = tar_id.to_i
		if tar_id == $ID_DOES_NOT_EXIST then
			return nil
		else
			return PlayerGuildMembershipContribution.where(:id => tar_id).first
		end
	end
end