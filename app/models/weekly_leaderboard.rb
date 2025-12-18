require_dependency 'util'
require_dependency 'redisutil'

class WeeklyLeaderboard < ApplicationRecord
	# add_column :weekly_leaderboards, :leaderboard_id, :int, :default => 0
	# add_column :weekly_leaderboards, :week_id, :int, :default => 0
	# add_column :weekly_leaderboards, :entry_cost, :int, :default => 0
	# add_column :weekly_leaderboards, :entry_cost_type, :int, :default => 0
	
	belongs_to :song_database
	has_many :weekly_leaderboard_participations, dependent: :destroy
	
	@@weekly_leaderboard_songkeys = {}
	@@weekly_leaderboard_songkeys_week_id = -1
	@@weekly_leaderboard_songkeys_data_updated_time = -1
	
	def self.is_songkey_weekly_leaderboard(songkey, dayid)
		week_id = get_week_for_dayid(dayid)
		data_updated_time = get_data_updated_time()
		if week_id != @@weekly_leaderboard_songkeys_week_id || @@weekly_leaderboard_songkeys_data_updated_time != data_updated_time
			@@weekly_leaderboard_songkeys.clear()
			
			WeeklyLeaderboard.where(:week_id => week_id).each { |itr| 
				@@weekly_leaderboard_songkeys[
					SongDatabase.songkey_for_songdatabase_id(itr.song_database_id)
				] = itr.id
			}
			
			@@weekly_leaderboard_songkeys_week_id = week_id
			@@weekly_leaderboard_songkeys_data_updated_time = data_updated_time
		end
		
		return @@weekly_leaderboard_songkeys.include?(songkey), @@weekly_leaderboard_songkeys[songkey]
	end
	
	def self.redis_key_for_ids_list_given_week_id(week_id)
		return "WeeklyLeaderboard_get_ids_list_for_week(%d)" % [week_id]
	end
	
	def self.get_ids_list_for_week(week_id)
		redis_key = WeeklyLeaderboard.redis_key_for_ids_list_given_week_id(week_id)
		rtv = redis_get_obj(redis_key)
		if rtv.nil? then
			rtv = []
			WeeklyLeaderboard.where(:week_id => week_id).each { |itr|
				rtv << itr.id
			}
			redis_set_obj(redis_key, rtv, 4.hours)
		end
		return rtv
	end
	
	def self.clear_cached_ids_list_for_weekid(week_id)
		redis_key = WeeklyLeaderboard.redis_key_for_ids_list_given_week_id(week_id)
		redis_del(redis_key)
	end
end
