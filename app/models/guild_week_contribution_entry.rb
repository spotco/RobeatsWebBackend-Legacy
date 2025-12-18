require_dependency 'util'
require_dependency 'redisutil'

class GuildWeekContributionEntry < ApplicationRecord
	# add_reference :guild_week_contribution_entries, :guild, foreign_key: true
	# add_column :guild_week_contribution_entries, :week_id, :integer, :default => 0
	# add_column :guild_week_contribution_entries, :selected_color, :integer, :default => 0
	# add_column :guild_week_contribution_entries, :contribution_points_total, :integer, :default => 0
	# add_index :guild_week_contribution_entries, [:guild_id]
	# add_index :guild_week_contribution_entries, [:week_id]
	# add_index :guild_week_contribution_entries, [:week_id, :contribution_points_total], order: {contribution_points_total: :desc}
	# add_index :guild_week_contribution_entries, [:guild_id,:week_id], unique: true, :name => "guild_week_contribution_unique"
	
	#TODO: looks like this reference isn't actually set up - likely can delete this
	#has_many :player_guild_membership_contribution
	
	belongs_to :guild
	
	def self.entry_redis_key(guildid,weekid) return "guild_week_contribution_entry_guild(%d)_week(%d)_currentweek(%d)" % [guildid,weekid, get_week()] end
	def self.clear_entry_from_cached(guildid,weekid) redis_del(GuildWeekContributionEntry.entry_redis_key(guildid,weekid)) end
	def self.get_guildid_week_contribution_info_from_cached(guildid, weekid)
		redis_key = GuildWeekContributionEntry.entry_redis_key(guildid, weekid)
		rtv_data = redis_get_obj(redis_key)
		if rtv_data.nil? then
			tar_entry = GuildWeekContributionEntry.where(:guild_id => guildid, :week_id => weekid).first
			rtv_data = {
				:IsEntered => !tar_entry.nil?,
				:WeekId => weekid,
				:SelectedColor => tar_entry.nil? ? 0 : tar_entry.selected_color,
				:ContributionPointsTotal => tar_entry.nil? ? 0 : tar_entry.contribution_points_total,
				:Rank => tar_entry.nil? ? 0 : tar_entry.weekly_rank(),
				:Total => tar_entry.nil? ? 0 : tar_entry.weekly_total()
			}
			if weekid == get_week() then
				redis_set_obj(redis_key, rtv_data, 10.minutes)
			else
				redis_set_obj(redis_key, rtv_data, $PARTIAL_EXPIRE_TIME)
			end
		end
		return rtv_data
	end
	
	def weekly_rank()
		#Benchmark.measure { GuildWeekContributionEntry.where(:week_id => 207).last.weekly_rank }
		query_result = ActiveRecord::Base.connection.execute("""
			SELECT ranked.row_number 
				FROM (
					SELECT id,row_number() 
					OVER (ORDER BY contribution_points_total DESC) 
					FROM guild_week_contribution_entries 
					WHERE week_id = %d
				) 
			AS ranked 
			WHERE ranked.id = %d;
		""" % [week_id,id]).first
		if query_result.nil? then
			return [0,weekly_total() - 1].max
		end
		rtv = query_result["row_number"]
		if rtv.nil? then
			return [0,weekly_total() - 1].max
		end
		return rtv - 1
	end
	
	def weekly_rank_v1()
		#Benchmark.measure { GuildWeekContributionEntry.where(:week_id => 207).last.weekly_rank_v1 }
		return GuildWeekContributionEntry.where(:week_id => week_id).order(contribution_points_total: :desc).pluck(:id).index(id)
	end
	
	def weekly_total()
		return GuildWeekContributionEntry.where(:week_id => week_id).count
	end
	

end

# TEST GENERATE
=begin
require 'util'
(0..1000).each { |i| tmp = Guild.new(); tmp.name = "GenGuildName%d" % [i]; tmp.save! }
Guild.all.each { |itr_guild| tmp = GuildWeekContributionEntry.new(); tmp.week_id = get_week(); tmp.contribution_points_total = (rand() * 1000).to_i; tmp.guild_id = itr_guild.id; tmp.save! }
=end