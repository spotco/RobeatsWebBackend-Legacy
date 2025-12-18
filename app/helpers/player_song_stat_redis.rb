require_dependency 'redisutil'

def pssredis_init_all()
	#require_dependency 'player_song_stat_redis'; ActiveRecord::Base.logger.level = 1; pssredis_init_all()
	SongDatabase.where("songname IS NOT NULL").order("songid").each { |itr_song_database|
		print("starting for songid(%d)\n" % [itr_song_database.songid])
		print("pssredis_init_for_songid(%d) took %.2f\n" % [itr_song_database.songid,pssredis_init_for_songid(itr_song_database.songid)])
	}
end

def pssredis_init_for_songid(songid)
	time_start = Time.now
	tar_songdatabase_id = SongDatabase.where(:songid => songid).first.id
	PlayerSongStat.where(:song_database_id => tar_songdatabase_id).each { |itr_pss|
		begin
			$redis_pss.zadd(pssredis_get_sortedset_key_for_songid(songid), itr_pss.best_score, itr_pss.id)
		rescue
		end
		sleep(0.01)
	}
	time_end = Time.now
	return time_end - time_start
end

def pssredis_info()
	rtv = {}
	begin
		rtv = $redis_pss.info()
	rescue
	end
	return rtv
end

#-------------- PlayerSongStat id
$REDIS_PSS_EXPIRE_TIME = 3.days

def pss_redis_get(key)
	rtv = nil
	begin
		rtv = $redis_pss.get(key)
	rescue
	end
	return rtv
end

def pss_redis_set(key, value, expire = nil)
	begin
		$redis_pss.set(key, value)
		if !expire.nil?
			$redis_pss.expire(key, expire.seconds.to_i)
		end
	rescue
	end
end

def pss_redis_del(key)
	begin
		$redis_pss.del(key)
	rescue
	end
end

def key_pssredis_id_for_songdatabase_id_player_id(song_database_id,player_id)
	return "PSS_id_songdatabase_%d_player_%d" % [song_database_id,player_id]
end

def key_pssredis_id_nil_for_songdatabase_id_player_id(song_database_id,player_id)
	return "PSS_id_nil_songdatabase_%d_player_%d" % [song_database_id,player_id]
end

def pssredis_get_playersongstat_id_for_songdatabase_id_player_id(song_database_id,player_id)
	redis_id_key = key_pssredis_id_for_songdatabase_id_player_id(song_database_id,player_id)
	playersongstat_id = pss_redis_get(redis_id_key)
	if playersongstat_id.nil?
		redis_id_nil_key = key_pssredis_id_nil_for_songdatabase_id_player_id(song_database_id,player_id)
		if !pss_redis_get(redis_id_nil_key).nil? then return nil end
		
		tar_playersongstat = PlayerSongStat.where(:song_database_id => song_database_id, :player_id => player_id).first
		if tar_playersongstat.nil?
			pss_redis_set(redis_id_nil_key, true, $REDIS_PSS_EXPIRE_TIME)
			return nil
		end
		playersongstat_id = tar_playersongstat.id
		pss_redis_set(redis_id_key, playersongstat_id, $REDIS_PSS_EXPIRE_TIME)
	else
		playersongstat_id = playersongstat_id.to_i
	end
	return playersongstat_id
end

#-------------- PlayerSongStat sortedset

def pssredis_get_sortedset_key_for_songid(songid) return "PSS_sortedset_%d" % [songid] end

def pssredis_delete_sortedset_for_songid(songid)
	begin
		$redis_pss.del(pssredis_get_sortedset_key_for_songid(songid))
	rescue
	end
end

def pssredis_add_playersongstat_sorted_score(player_id, playersongstat_id, song_database_id, best_score)
	playersongstat_id = pssredis_get_playersongstat_id_for_songdatabase_id_player_id(song_database_id,player_id)
	songid = SongDatabase.songkey_for_songdatabase_id(song_database_id)
	if playersongstat_id.nil? then return end
	begin
		$redis_pss.zadd(pssredis_get_sortedset_key_for_songid(songid), best_score, playersongstat_id)
	rescue
	end
end

#not called in production code, not optimized
# def pssredis_add_playersongstat(playersongstat_id, song_database_id, best_score)
# 	tar_playersongstat = PlayerSongStat.where(:id => playersongstat_id).first
# 	if tar_playersongstat.nil? then 
# 		print("pssredis_add_playersongstat(%d) not found", playersongstat_id)
# 		return 
# 	end
# 	songid = SongDatabase.songkey_for_songdatabase_id(tar_playersongstat.song_database_id)
# 	begin
# 		$redis_pss.zadd(pssredis_get_sortedset_key_for_songid(songid), tar_playersongstat.best_score, tar_playersongstat.id)
# 	rescue
# 	end
# end

#not called in production code (only scripts), not optimized
def pssredis_remove_playersongstat(playersongstat_id)
	tar_playersongstat = PlayerSongStat.where(:id => playersongstat_id).first
	if tar_playersongstat.nil? then return end
	songid = SongDatabase.songkey_for_songdatabase_id(tar_playersongstat.song_database_id)
	begin
		$redis_pss.zrem(pssredis_get_sortedset_key_for_songid(songid), tar_playersongstat.id)
	rescue
	end
end

def pssredis_get_rank_for_playersongstat_id_and_songdatabaseid(playersongstat_id, song_database_id)
	#was here before, probably shouldn't be
	#pssredis_add_playersongstat(playersongstat_id, song_database_id)
	
	songid = SongDatabase.songkey_for_songdatabase_id(song_database_id)
	rtv = nil
	begin
		rtv = $redis_pss.zrevrank(pssredis_get_sortedset_key_for_songid(songid), playersongstat_id)
	rescue
	end
	
	if rtv.nil?
		return -1
	end
	return rtv + 1 #redis sorted set is 0 indexed
end

def pssredis_get_sortedset_count_for_songid(songid)
	rtv = nil
	
	begin
		rtv = $redis_pss.zcard(pssredis_get_sortedset_key_for_songid(songid))
	rescue
	end
	
	if rtv.nil? 
		rtv = 0 
	end
	return rtv
end

def pssredis_get_playersongstat_id_nth_for_songid(nth, songid)
	rtv = nil
	
	begin
		rtv = $redis_pss.zrevrange(pssredis_get_sortedset_key_for_songid(songid), nth, nth)
	rescue
	end
	
	if rtv.nil?
		return -1
	end
	return rtv[0]
end