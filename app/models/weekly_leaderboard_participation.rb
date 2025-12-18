require_dependency 'redisutil'

class WeeklyLeaderboardParticipation < ApplicationRecord
	# add_column :weekly_leaderboard_participations, :best_score, :int, :default => 0
	# add_column :weekly_leaderboard_participations, :best_gearmult, :int, :default => 0
	# add_column :weekly_leaderboard_participations, :best_accuracy, :float, :default => 0
	# add_column :weekly_leaderboard_participations, :best_gearpower, :int, :default => 0
	# add_column :weekly_leaderboard_participations, :attempts, :int, :default => 0
	# add_column :weekly_leaderboard_participations, :is_valid, :boolean, :default => true
	# add_column :weekly_leaderboard_participations, :reward_claimed, :boolean, :default => false

	belongs_to :weekly_leaderboard, :counter_cache => true
	belongs_to :player
	
	def to_obj
		if player.nil?
			return {
				:PlayerName => "",
				:RbxID => 0,
				:Score => 0,
				:GearMult => 0,
				:Place => 0,
				:Valid => false,
				:Attempts => 0
			}
		end
		
		use_best_gearmult_val = best_gearmult
		if use_best_gearmult_val == Float::INFINITY then
			use_best_gearmult_val = -1
		end
		
		return {
			:PlayerName => player.rbxname,
			:RbxID => player.rbxid,
			:Score => best_score,
			:GearMult => use_best_gearmult_val,
			:Place => -1,
			:Valid => true,
			:Attempts => attempts
		}
	end
	
	def self.get_redeemable_participations(tar_playerid, weekid)
		return WeeklyLeaderboardParticipation
			.joins("JOIN weekly_leaderboards ON weekly_leaderboards.id = weekly_leaderboard_participations.weekly_leaderboard_id")
			.where(:player_id => tar_playerid)
			.where("weekly_leaderboards.week_id < ?", weekid)
			.where(:reward_claimed => false)
			.where("weekly_leaderboard_participations.attempts > 0")
	end
	
	def self.__redis_leaderboard_key_rbxid_leaderboardid(rbxid, weekly_leaderboard_id)
		throw :__redis_leaderboard_key_rbxid_leaderboardid if !rbxid.is_a?(Integer)
		throw :__redis_leaderboard_key_rbxid_leaderboardid if !weekly_leaderboard_id.is_a?(Integer)
		return "leaderboard_rbxid(%d)_leaderboardid(%d)" % [rbxid, weekly_leaderboard_id]
	end
	
	$EXPIRE_TIME = 3.hours
	
	def self.get_active_leaderboard_participation_id_for_rbxid_and_songkey(rbxid, songkey, dayid)
		is_weekly_leaderboard, weekly_leaderboard_id = WeeklyLeaderboard.is_songkey_weekly_leaderboard(songkey, dayid)
		if is_weekly_leaderboard != true
			return nil
		end
		redis_key = WeeklyLeaderboardParticipation.__redis_leaderboard_key_rbxid_leaderboardid(rbxid, weekly_leaderboard_id)
		rtv = redis_get(redis_key)
		if rtv.nil?
			tar_participation = WeeklyLeaderboardParticipation.where(:player_id => Player.player_rbxid_to_playerid(rbxid), :weekly_leaderboard_id => weekly_leaderboard_id).first
			if tar_participation != nil
				rtv = tar_participation.id
				redis_set(redis_key, tar_participation.id, $EXPIRE_TIME)
			end
		end
		return rtv
	end
	
	def self.write_leaderboard_play(rbxid, songkey, score, accuracy, gearmult, gearpower, dayid)
		participation_id = WeeklyLeaderboardParticipation.get_active_leaderboard_participation_id_for_rbxid_and_songkey(rbxid, songkey, dayid)
		if participation_id.nil?
			return false, "WeeklyLeaderboardParticipation id not found"
		end
		
		tar_participation = WeeklyLeaderboardParticipation.where(:id => participation_id).first
		if tar_participation.nil?
			return false, "WeeklyLeaderboardParticipation of id(#{participation_id}) not found"
		end
		
		msg = ""
		if score > tar_participation.best_score
			tar_participation.best_score = score
			tar_participation.best_gearmult = gearmult
			tar_participation.best_accuracy = accuracy
			tar_participation.best_gearpower = gearpower
			msg = "Updated WeeklyLeaderboardParticipation of id(#{participation_id}) HIGHSCORE(#{score}) attempts #{tar_participation.attempts+1}"
		else
			msg = "Updated WeeklyLeaderboardParticipation of id(#{participation_id}) attempts #{tar_participation.attempts+1}"
		end
		tar_participation.attempts = tar_participation.attempts + 1
		tar_participation.save()
		return true, msg
	end
	
	def self.get_ranked_participation_from_weekid_leaderboardid_playerid(week_id, leaderboard_id, player_id)
		result = WeeklyLeaderboardParticipation.find_by_sql(%{
			WITH sorted_rows AS (
				SELECT
					weekly_leaderboard_participations.*,
					ROW_NUMBER() OVER(ORDER BY weekly_leaderboard_participations.best_score DESC) AS rank
				FROM weekly_leaderboard_participations
				JOIN weekly_leaderboards ON weekly_leaderboard_participations.weekly_leaderboard_id = weekly_leaderboards.id
				WHERE weekly_leaderboard_participations.attempts > 0 AND weekly_leaderboards.week_id = %d AND weekly_leaderboards.leaderboard_id = %d
			)
			SELECT rows.*
			FROM sorted_rows rows
			WHERE rows.player_id = %d;
		} % [week_id, leaderboard_id, player_id]).first
		return result
	end
	
	def self.get_ranked_participations_from_weekid_leaderboardid_ranks(week_id, leaderboard_id, ranks)
		result = WeeklyLeaderboardParticipation.find_by_sql(%{
			WITH sorted_rows AS (
				SELECT
					weekly_leaderboard_participations.*,
					ROW_NUMBER() OVER(ORDER BY weekly_leaderboard_participations.best_score DESC) AS rank
				FROM weekly_leaderboard_participations
				JOIN weekly_leaderboards ON weekly_leaderboard_participations.weekly_leaderboard_id = weekly_leaderboards.id
				WHERE weekly_leaderboard_participations.attempts > 0 AND weekly_leaderboards.week_id = %d AND weekly_leaderboards.leaderboard_id = %d
			)
			SELECT rows.*
			FROM sorted_rows rows
			WHERE rows.rank IN (%s);
		} % [week_id, leaderboard_id, ranks.join(",")])
		return result
	end
	
	def self.redis_key_for_count_given_weekid_playerid(week_id, player_id)
		return "WeeklyLeaderboardParticipation_count_weekid(%d)_playerid(%d)" % [week_id, player_id]
	end
	
	def self.get_count_for_week_and_playerid(week_id, player_id)
		redis_key = WeeklyLeaderboardParticipation.redis_key_for_count_given_weekid_playerid(week_id,player_id)
		rtv = redis_get_int(redis_key)
		if rtv.nil? then
			rtv = WeeklyLeaderboardParticipation.where(
				:weekly_leaderboard_id => WeeklyLeaderboard.get_ids_list_for_week(week_id), 
				:player_id => player_id
			).count
			redis_set_int(redis_key, rtv, 4.hours)
		end
		return rtv
	end
	
	def self.clear_cached_count_for_weekid_playerid(week_id, player_id)
		redis_key = WeeklyLeaderboardParticipation.redis_key_for_count_given_weekid_playerid(week_id,player_id)
		redis_del(redis_key)
	end
end
