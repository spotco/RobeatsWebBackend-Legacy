require_dependency 'util'

class MissionController < ApplicationController
	
	def create_daily
		verify_password(params[:pw])
		
		json_blob = JSON.parse(params[:json].to_s)
		
		json_blob.each { |day_missions|
			mission_day = day_missions["Day"].to_i
			used_mission_ids = {}
			day_missions["Missions"].each { |itr_item|
				mission_id = itr_item["ID"].to_i
				used_mission_ids[mission_id] = true
			}
			DailyMission.where(:day => mission_day).each { |itr|
				if !used_mission_ids.include?(itr.mission_id) then
					itr.destroy!
				end
			}
		}
		
		json_blob.each { |day_missions|
			mission_day = day_missions["Day"].to_i
			day_missions["Missions"].each { |itr_item|
				mission_id = itr_item["ID"].to_i
				type = itr_item["Type"].to_i
				difficulty = itr_item["Difficulty"].to_i
				song_key = itr_item["TargetSong"].to_i
				count = itr_item["Count"].to_i
				players_required = itr_item["PlayersRequired"].to_i
				reward_type = itr_item["RewardType"].to_i
				reward_amount = itr_item["RewardAmount"].to_i
		
				tar_dailymission = DailyMission.where(:day => mission_day).where(:mission_id => mission_id).first
				if tar_dailymission == nil
					tar_dailymission = DailyMission.new()
					tar_dailymission.day = mission_day
					tar_dailymission.mission_id = mission_id
				end
				
				tar_songdatabase = SongDatabase.find_by(songid: song_key)
				if tar_songdatabase == nil || song_key <= 0
					tar_dailymission.song_database_id = nil
				else
					tar_dailymission.song_database_id = tar_songdatabase.id
				end
				
				tar_dailymission.mission_type = type
				tar_dailymission.difficulty = difficulty
				tar_dailymission.count = count
				tar_dailymission.players_required = players_required
				tar_dailymission.reward_type = reward_type
				tar_dailymission.reward_amount = reward_amount
				
				tar_dailymission.save()
			}
		}
		
		notify_data_updated()
		
		render :plain => "ok"
	end
	
	def create_weekly
		verify_password(params[:pw])
		
		json_blob = JSON.parse(params[:json].to_s)
		json_blob.each { |week_missions|
			mission_week_id = week_missions["Week"].to_i
			week_missions["Missions"].each { |itr_item|
				mission_id = itr_item["ID"].to_i
				type = itr_item["Type"].to_i
				difficulty = itr_item["Difficulty"].to_i
				song_key = itr_item["TargetSong"].to_i
				count = itr_item["Count"].to_i
				players_required = itr_item["PlayersRequired"].to_i
				reward_type = itr_item["RewardType"].to_i
				reward_amount = itr_item["RewardAmount"].to_i
		
				tar_weeklymission = WeeklyMission.where(:week_id => mission_week_id).where(:mission_id => mission_id).first
				if tar_weeklymission.nil?
					tar_weeklymission = WeeklyMission.new()
					tar_weeklymission.week_id = mission_week_id
					tar_weeklymission.mission_id = mission_id
				end
				
				tar_songdatabase = SongDatabase.find_by(songid: song_key)
				if tar_songdatabase == nil || song_key <= 0
					tar_weeklymission.song_database_id = nil
				else
					tar_weeklymission.song_database_id = tar_songdatabase.id
				end
				
				tar_weeklymission.mission_type = type
				tar_weeklymission.difficulty = difficulty
				tar_weeklymission.count = count
				tar_weeklymission.players_required = players_required
				tar_weeklymission.reward_type = reward_type
				tar_weeklymission.reward_amount = reward_amount
				
				tar_weeklymission.save()
			}
		}
		
		notify_data_updated()
		
		render :plain => "ok"
	end
	
	def get
		tar_day_id = params[:dayid]
		if tar_day_id == nil then
			tar_day_id = get_day_id()
		else
			tar_day_id = tar_day_id.to_i
		end
		
		tar_week_id = get_week_for_dayid(tar_day_id)
		
		daily_missions = []
		weekly_missions = []
		
		DailyMission.where(:day => tar_day_id).each { |itr|
			target_songid = -1
			target_song_naked_max_score = 0
			if itr.song_database != nil
				song_database = itr.song_database
				target_songid = song_database.songid
				target_song_naked_max_score = song_database.naked_max_score
			end
			daily_missions << {
				:ID => itr.mission_id,
				:Type => itr.mission_type,
				:Difficulty => itr.difficulty,
				:TargetSong => target_songid,
				:Count => itr.count,
				:PlayersRequired => itr.players_required,
				:RewardType => itr.reward_type,
				:RewardAmount => itr.reward_amount,
				:SongNakedMaxScore => target_song_naked_max_score,
			}
		}
		
		WeeklyMission.where(:week_id => tar_week_id).each { |itr|
			target_songid = -1
			target_song_naked_max_score = 0
			song_database = itr.song_database
			if song_database != nil
				target_songid = song_database.songid
				target_song_naked_max_score = song_database.naked_max_score
			end
			weekly_missions << {
				:ID => itr.mission_id,
				:Type => itr.mission_type,
				:Difficulty => itr.difficulty,
				:TargetSong => target_songid,
				:Count => itr.count,
				:PlayersRequired => itr.players_required,
				:RewardType => itr.reward_type,
				:RewardAmount => itr.reward_amount,
				:SongNakedMaxScore => target_song_naked_max_score,
			}
		}
		
		render :json => {
			:Day => tar_day_id,
			:Week => tar_week_id,
			:Daily => daily_missions,
			:Weekly => weekly_missions
		}
	end
end
