require_dependency 'util'
require_dependency 'player_song_stat_collection'

class PlayerSongStatsController < ApplicationController
	
	def get
		if $pss_enabled == true then
			if params[:rbxid].nil?
				throw "missing params"
			end
			rbxid = params[:rbxid].to_i
			player_song_stat_collection = PlayerSongStatCollection.create_from_stored_for_rbxid(rbxid)
			render :json => player_song_stat_collection.to_json_str()
		else
			render :json => PlayerSongStatCollection.new().to_json_str()
		end		
	end
	
	def get_dayid_from_params()
		tar_day_id = params[:dayid]
		if tar_day_id == nil then
			tar_day_id = get_day_id()
		else
			tar_day_id = tar_day_id.to_i
		end
		return tar_day_id
	end
	
	def batch_write_song_play
		verify_api_password()
		if params[:api_data_json].nil? || params[:selected_song_key].nil? || params[:num_leavers].nil?
			throw "missing_params"
		end
		
		songkey = params[:selected_song_key].to_i
		api_data = JSON.parse(params[:api_data_json], {:symbolize_names => true})
		
		stat_collection_infos = []
		api_data.each { |data|
			rbxid = data[:rbxid].to_i
			Player.get_create_player(rbxid)
			songkey = data[:songid].to_i
			score = data[:score].to_i
			grade = data[:grade].to_i
			
			naked_score = data[:naked_score].to_i
			gear_mult = 1
			if naked_score != 0 then
				gear_mult = Float(score) / Float(naked_score)
			end
			accuracy = data[:accuracy].to_f
			
			dayid = get_dayid_from_params()
			
			#8/28/2025 - WeeklyLeaderboardParticipation write disabled
			did_find_weekly_leaderboard = false
			weekly_leaderboard_msg = ""
			#did_find_weekly_leaderboard, weekly_leaderboard_msg = WeeklyLeaderboardParticipation.write_leaderboard_play(rbxid, songkey, score, accuracy, gear_mult, data[:gear_power],dayid)
			
			if $pss_enabled == true then
				# Write PlayerSongStat and SongDatabase max score/nakedscore
				stored_stat_collection = PlayerSongStatCollection.create_from_stored_for_rbxid(rbxid)
				is_new_best_score, is_new_best_grade, old_score, old_grade = stored_stat_collection.add_play(rbxid, songkey, score, naked_score, accuracy, grade)
				stat_collection_infos << [stored_stat_collection, rbxid, songkey, is_new_best_score, is_new_best_grade, old_score, old_grade, did_find_weekly_leaderboard, weekly_leaderboard_msg]
			else
				is_new_best_score = false
				is_new_best_grade = false
				old_score = 0
				old_grade = 0
				stat_collection_infos << [PlayerSongStatCollection.new, rbxid, songkey, is_new_best_score, is_new_best_grade, old_score, old_grade, did_find_weekly_leaderboard, weekly_leaderboard_msg]
			end
		}
		
		rtv = []
		stat_collection_infos.each { |itr|
			stored_stat_collection, rbxid, songkey, is_new_best_score, is_new_best_grade, old_score, old_grade, did_find_weekly_leaderboard, weekly_leaderboard_msg = itr
			out_data = stored_stat_collection.get_write_response_data(rbxid, songkey, is_new_best_score, is_new_best_grade, old_score, old_grade)
			out_data[:DidFindWeeklyLeaderboard] = did_find_weekly_leaderboard
			out_data[:WeeklyLeaderboardMsg] = weekly_leaderboard_msg
			rtv << out_data
		}
		
		#disabled (not used)
		# if $write_matchendevt_enabled == true then
		# 	WriteMatchevtJob.perform_later(params[:selected_song_key], params[:num_leavers], api_data)
		# end
		
		render :json => rtv
	end
	
	def get_rank
		if params[:rbxid].nil? || params[:songid].nil?
			throw "missing_params"
		end
		rbxid = params[:rbxid].to_i
		songkey = params[:songid].to_i
		
		if $pss_enabled == true then
			player_id = Player.player_rbxid_to_playerid(rbxid)
			song_database_id = SongDatabase.songdatabase_id_for_songkey(songkey)
			
			derived_stat = PlayerSongStat.get_ranked_playersongstat(song_database_id, player_id)
			
			derived_rank = 0
			derived_total_count = 0
			if !derived_stat.nil?
				derived_rank = derived_stat.rank
				derived_total_count = derived_stat.total_count
			end
			
			render :json => {
				:SongKey => songkey,
				:Rank => derived_rank,
				:TotalCount => derived_total_count
			}
		else
			render :json => {
				:SongKey => songkey,
				:Rank => 0,
				:TotalCount => 0
			}
		end
	end
	
end