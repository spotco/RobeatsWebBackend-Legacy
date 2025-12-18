require_dependency 'util'
require_dependency 'player_song_stat_redis'

class PlayerSongStat < ApplicationRecord
	# best_score (int)
	# play_count (int)
	# best_grade (int)
	# best_score_time (datetime)
	
	# :best_naked_score
	# :best_score_accuracy

	belongs_to :player
	belongs_to :song_database
	
	attr_writer :total_count
	def total_count 
		@total_count.nil? ? 0 : @total_count 
	end
	attr_writer :rank
	def rank
		@rank.nil? ? 0 : @rank
	end

	def self._song_database_id_to_matview_name(song_database_id)
		return "player_song_stat_ranked_matview_%d" % [song_database_id]
	end

	def self.get_first_ranked_playersongstat_id(song_database_id)
		total_count = PlayerSongStat.get_total_count_for_songdatabaseid(song_database_id)
		for i in 0..total_count do
			itr_id = pssredis_get_playersongstat_id_nth_for_songid(i, SongDatabase.songkey_for_songdatabase_id(song_database_id))
			if PlayerSongStat.where(:id => itr_id).count > 0
				return itr_id
			end
		end
		return -1
	end

	def self.get_total_count_for_songdatabaseid(song_database_id)
		return pssredis_get_sortedset_count_for_songid(SongDatabase.songkey_for_songdatabase_id(song_database_id))
	end

	def self.get_ranked_playersongstat(song_database_id, player_id)
		rtv = PlayerSongStat.new()
		rtv.id = pssredis_get_playersongstat_id_for_songdatabase_id_player_id(song_database_id,player_id)
		rtv.song_database_id = song_database_id
		rtv.player_id = player_id
		
		begin
			rtv.rank = pssredis_get_rank_for_playersongstat_id_and_songdatabaseid(rtv.id, song_database_id)
			rtv.total_count = PlayerSongStat.get_total_count_for_songdatabaseid(song_database_id)
		rescue
			rtv.rank = -1
			rtv.total_count = -1
		end
		return rtv
	end
	
	#not called in production code (only scripts), not optimized
	# def self.update_added_playersongstat(playersongstat_id, song_database_id, score)
	# 	pssredis_add_playersongstat(playersongstat_id, song_database_id, score)
	# end
	
	#not called in production code (only scripts), not optimized
	# def self.update_removed_playersongstat(playersongstat_id)
	# 	pssredis_remove_playersongstat(playersongstat_id)
	# end
end

	# def self._get_ranked_playersongstat_slow(song_database_id, player_id)
	# 	sql_result = PlayerSongStat.find_by_sql(%{
	# 		WITH sorted_rows AS (
	# 			SELECT
	# 				player_song_stats.*,
	# 				ROW_NUMBER() OVER(ORDER BY player_song_stats.best_score DESC) AS rank_sql
	# 			FROM player_song_stats
	# 			WHERE player_song_stats.song_database_id = %d
	# 		)
	# 		SELECT rows.*, (SELECT COUNT(*) FROM sorted_rows) AS total_count_sql
	# 		FROM sorted_rows rows
	# 		WHERE rows.player_id = %d;
	# 	} % [song_database_id, player_id]).first
	# 
	# 	rtv = PlayerSongStat.where(:song_database_id => song_database_id, :player_id => player_id).first
	# 	rtv.rank = sql_result.rank_sql
	# 	rtv.total_count = sql_result.total_count_sql
	# 
	# 	return rtv
	# end
