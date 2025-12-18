require_dependency "util"
require_dependency "mongoutil"

class WriteMatchevtJob < ApplicationJob
  queue_as :default

  def perform(songkey, num_leavers, api_data)
		songdatabase_id = SongDatabase.songdatabase_id_for_songkey(songkey)
		
		neu_match_end_evt = MatchEndEvt.new()
		neu_match_end_evt.song_database_id = songdatabase_id
		neu_match_end_evt.num_leavers = num_leavers
		
		if !neu_match_end_evt.valid? then throw neu_match_end_evt.errors.full_messages end
		
		neu_match_end_evt.save()
		
		api_data.each { |data|
			rbxid = data[:rbxid].to_i
			score = data[:score].to_i
			play_json = JSON.parse(data[:play_json].to_s, {:symbolize_names => true})
			
			player_id = Player.player_rbxid_to_playerid(rbxid)
			
			itr_matchplayer = neu_match_end_evt.match_end_evt_players.new()
			itr_matchplayer.player_id = player_id
			itr_matchplayer.song_database_id = songdatabase_id
		
			itr_matchplayer.score = score
			itr_matchplayer.accuracy = play_json[:accuracy]
			if Float(play_json[:naked_score]) == 0
				itr_matchplayer.naked_score = 0
			else
				itr_matchplayer.naked_score = Float(play_json[:score]) / Float(play_json[:naked_score])
			end
			
			if play_json.key?(:perfect_time)
				itr_matchplayer.perfect_time = play_json[:perfect_time].to_i
			end
			if play_json.key?(:avg_ms_delta)
				itr_matchplayer.avg_ms_delta = Float(play_json[:avg_ms_delta])
			end
			if play_json.key?(:avg_ms_delta_ct)
				itr_matchplayer.avg_ms_delta_ct = play_json[:avg_ms_delta_ct].to_i
			end
			
			if !itr_matchplayer.valid? then throw itr_matchplayer.errors.full_messages end
				
			if $mdb_log
				mdb_log_match_end_evt_player(rbxid, songkey, itr_matchplayer.score, itr_matchplayer.naked_score, itr_matchplayer.accuracy, itr_matchplayer.avg_ms_delta, itr_matchplayer.avg_ms_delta_ct, itr_matchplayer.perfect_time)
			else
				itr_matchplayer.save()
			end
		}
  end
end