require_dependency "mongoutil"

class SongStatsController < ApplicationController

def song_stats_view
	render :template => "song_stats_view"
end

def score_stats_view
	render :template => "score_stats_view"
end

def song_stats_for_songid(tar_songid)
	songdatabase = SongDatabase.where(:id => SongDatabase.songdatabase_id_for_songkey(tar_songid)).first
	player_max_score = songdatabase.max_score
	player_max_nakedscore = songdatabase.naked_max_score
	
	return {
		:songid => tar_songid,
		:playcount => PlayerSongStat.get_total_count_for_songdatabaseid(SongDatabase.songdatabase_id_for_songkey(tar_songid)),
		:naked_max => player_max_nakedscore,
		:player_max_score => player_max_score
	}
end

def get_song_stats
	render :json => song_stats_for_songid(params[:songid].to_i)
end

def get_playcount_list
	timeframe_days = params[:timeframe_days].to_i
	day_offset = params[:day_offset].to_i
	limit = params[:limit].to_i

	current_day = get_day_id()
	songkeys_onsale = []
	SongShopSale.where('day >= ? AND day <= ?', current_day - timeframe_days - day_offset, current_day - day_offset).each { |x|
		songkeys_onsale << x.song_key
	}
	
	rtv = []
	mdb_match_end_evt_player().aggregate([
		{
			'$match' => { 
				created_at: {
					'$gte'=> DateTime.now - timeframe_days - day_offset,
					'$lte'=> DateTime.now - day_offset
				}
			}
		},
		{
			'$group' => {
				'_id' => "$songkey",
				'play_count' => { '$sum' => 1 }
			}
		},
		{
			'$sort' => { 'play_count' => -1 }
		}
	]).first(limit).each { |itr|
		#puts "%s (%d) count(%d)" % [ SongDatabase.where(:songid => itr["_id"]).first.songname , itr["_id"], itr["play_count"]]
		rtv << {
			:songid => itr["_id"],
			:count => itr["play_count"],
			:onsale => songkeys_onsale.include?(itr["_id"])
		}
	}
	
	render :json => rtv
end

end
