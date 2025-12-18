require_dependency 'roblox_datastore_util'
require_dependency 'redisutil'
require 'set'
require 'thread'
require 'concurrent'
require 'io/console'
require 'logger'

# local prefix="-S"; local songid=2018; print(game:GetService("DataStoreService"):GetDataStore("PlayerSongPlay"):GetAsync(string.format("%ssong%d_top", prefix, songid)))
#   {
#     "A": 1,
#     "GP": 0,
#     "GS": 8469588,
#     "MM": 1,
#     "N": "middlegirl2013",
#     "NS": 203837,
#     "R": 38324738,
#     "S": 1,
#     "T": 1733135886
#   },

def song_key_get_ds_top_plays(song_key, ds_prefix="")
	load_roblox_api_key()
	did_complete = false
	success = false
	response_tab = {}
	while did_complete != true do
		begin
			success, response_tab = datastore_get(
				"PlayerSongPlay",
				"#{ds_prefix}song#{song_key}_top"
			)
			did_complete = true
		rescue => exception
			puts "song_key_get_ds_top_plays Exception: #{exception}, retrying in 2.5 second(s)"
			sleep(2.5)
		end
	end
	return success, response_tab["value"]
end

def song_key_get_ds_average_naked_score(song_key, ds_prefix="")
	raise "invalid song key" if !song_key.is_a?(Integer)
	redis_key = "ds_player_song_play_util#song_key_get_average_naked_score(%d)%s" % [song_key, ds_prefix]
	
	redis_data = redis_get_obj(redis_key)
	if !redis_data.nil?
		#puts "Cache hit for song_key_get_ds_average_naked_score(#{song_key}): #{redis_data[0]}"
		return redis_data[0], redis_data[1]
	end
	
	success, top_plays = song_key_get_ds_top_plays(song_key, ds_prefix)
	return 0, 0 unless success && top_plays.any?
	
	total_naked_score = 0
	count = 0
	top_plays.first(25).each do |play|
		ns = play["NS"]
		if ns.is_a?(Integer) && ns > 0
			total_naked_score += ns
			count += 1
		end
	end
	
	average = (count > 0 ? total_naked_score.to_f / count : 0).floor
	redis_set_obj(redis_key, [average, count], 30.minutes + rand(0.0..30.0).minutes)
	return [average, count]
end