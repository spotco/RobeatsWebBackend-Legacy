require_dependency 'util'

class WeeklyLeaderboardController < ApplicationController
	
	def get_weekid_from_params()
		tar_day_id = params[:dayid]
		if tar_day_id == nil then
			tar_day_id = get_day_id()
		else
			tar_day_id = tar_day_id.to_i
		end
		return get_week_for_dayid(tar_day_id), tar_day_id
	end
	
	def get_weekly_leaderboard_from_weekid_and_leaderboardid(weekid, leaderboard_id)
		return WeeklyLeaderboard.where(:week_id => weekid, :leaderboard_id => leaderboard_id).first
	end
	
	def get_info
		weekid,dayid = get_weekid_from_params()
		limit_count = 10
		if !params[:limit].nil?
			limit_count = params[:limit].to_i
		end
		
		rtv = []
		max_song_index = WeeklyLeaderboard.where(:week_id => weekid).count - 1
		WeeklyLeaderboard.where(:week_id => weekid).each { |itr|
			
			top_scores = []
			i_place = 1
			WeeklyLeaderboardParticipation.where(:weekly_leaderboard_id => itr.id).where("attempts > 0").order(best_score: :desc).limit(limit_count).each { |itr_participation|
		  	itr_participation_obj = itr_participation.to_obj()
				itr_participation_obj[:Place] = i_place
				top_scores << itr_participation_obj
				i_place = i_place + 1
			}
			
			rtv << {
				:SongKey => SongDatabase.songkey_for_songdatabase_id(itr.song_database_id),
				:TimeRemaining => get_time_to_next_week(),
				:TotalParticipants => itr.weekly_leaderboard_participations_count,
				:SongIndex => itr.leaderboard_id,
				:MaxSongIndex => max_song_index,
				
				:LeaderboardPlaces => top_scores,
				
				:EntryPrice => itr.entry_cost,
				:EntryPriceType => itr.entry_cost_type,
				
				:WeekID => itr.week_id
			}
		}
		
		render :json => rtv
	end
	
	def get_player_info
		verify_api_password()
		rbxid = params[:rbxid]
		tar_playerid = Player.player_rbxid_to_playerid(rbxid)
		leaderboard_id = params[:leaderboardid]
		
		weekid = get_weekid_from_params()[0]
		tar_leaderboard = get_weekly_leaderboard_from_weekid_and_leaderboardid(weekid, leaderboard_id)
		if tar_leaderboard.nil?
			render :json => {
				:IsEntered => false,
				:YouDisplayAbove => WeeklyLeaderboardParticipation.new().to_obj(),
				:YouDisplay => WeeklyLeaderboardParticipation.new().to_obj(),
				:YouDisplayBelow => WeeklyLeaderboardParticipation.new().to_obj()
			}
		end
		
		is_entered = false
		tar_participation = WeeklyLeaderboardParticipation.where(
			:player_id => tar_playerid, 
			:weekly_leaderboard_id => tar_leaderboard.id).first
		if tar_participation != nil
			is_entered = true
		end
		
		you_display_above = WeeklyLeaderboardParticipation.new().to_obj()
		you_display = WeeklyLeaderboardParticipation.new().to_obj()
		you_display_below = WeeklyLeaderboardParticipation.new().to_obj()
		
		ranked_player_participation = WeeklyLeaderboardParticipation.get_ranked_participation_from_weekid_leaderboardid_playerid(weekid, leaderboard_id, tar_playerid)
		if !ranked_player_participation.nil? && ranked_player_participation.attempts > 0
			you_display = ranked_player_participation.to_obj()
			tar_player_rank = ranked_player_participation.rank
			you_display[:Place] = tar_player_rank
			
			ranks_to_check = []
			rank_above = tar_player_rank - 1
			rank_below = tar_player_rank + 1
			if tar_player_rank > 1
				ranks_to_check << rank_above
			end
			ranks_to_check << rank_below
			WeeklyLeaderboardParticipation.get_ranked_participations_from_weekid_leaderboardid_ranks(weekid, leaderboard_id, ranks_to_check).each { |itr_participation|
				if itr_participation.rank == rank_above
					you_display_above = itr_participation.to_obj()
					you_display_above[:Place] = itr_participation.rank
				elsif itr_participation.rank == rank_below
					you_display_below = itr_participation.to_obj()
					you_display_below[:Place] = itr_participation.rank
				end
			}
		end
		
		rtv = {
			:IsEntered => is_entered,
			:YouDisplayAbove => you_display_above,
			:YouDisplay => you_display,
			:YouDisplayBelow => you_display_below
		}
		
		render :json => rtv
	end
	
	def player_enter_leaderboard
		verify_api_password()
		rbxid = params[:rbxid]
		tar_playerid = Player.player_rbxid_to_playerid(rbxid)
		leaderboard_id = params[:leaderboardid]
		
		weekid = get_weekid_from_params()[0]
		tar_leaderboard = get_weekly_leaderboard_from_weekid_and_leaderboardid(weekid, leaderboard_id)
		if tar_leaderboard.nil?
			render :json => { :ok => false }
		end
		
		tar_participation = WeeklyLeaderboardParticipation.where(
			:player_id => tar_playerid, 
			:weekly_leaderboard_id => tar_leaderboard.id).first
			
		if !tar_participation.nil?
			throw "leaderboard participation already exists"
		end
		
		tar_participation = WeeklyLeaderboardParticipation.new()
		tar_participation.weekly_leaderboard_id = tar_leaderboard.id
		tar_participation.player_id = tar_playerid
		
		if !tar_participation.valid?
			throw tar_participation.errors.full_messages
		end
		
		tar_participation.save()
		
		WeeklyLeaderboardParticipation.clear_cached_count_for_weekid_playerid(weekid, tar_playerid)
		
		render :json => { :ok => true }
	end
	
	def player_get_pending_rewards
		verify_api_password()
		rbxid = params[:rbxid]
		tar_playerid = Player.player_rbxid_to_playerid(rbxid)
		weekid = get_weekid_from_params()[0]
		
		redeemable_participations = WeeklyLeaderboardParticipation.get_redeemable_participations(tar_playerid, weekid)
		render :json => {
			:Count => redeemable_participations.count
		}
	end
	
	def player_claim_rewards
		verify_api_password()
		rbxid = params[:rbxid]
		tar_playerid = Player.player_rbxid_to_playerid(rbxid)
		weekid = get_weekid_from_params()[0]
		
		rtv = []
		redeemable_participations = WeeklyLeaderboardParticipation.get_redeemable_participations(tar_playerid, weekid)
		redeemable_participations.each { |itr_participation|
			itr_participation.reward_claimed = true
			itr_participation.save()
			
			ranked_participation = WeeklyLeaderboardParticipation.get_ranked_participation_from_weekid_leaderboardid_playerid(
				itr_participation.weekly_leaderboard.week_id, 
				itr_participation.weekly_leaderboard.leaderboard_id, 
				tar_playerid
			)
			if !ranked_participation.nil? && !ranked_participation.rank.nil?
				rtv << {
					:Rank => ranked_participation.rank,
					:Week => itr_participation.weekly_leaderboard.week_id,
					:SongKey => SongDatabase.songkey_for_songdatabase_id(itr_participation.weekly_leaderboard.song_database_id)
				}
			end
		}
		
		render :json => rtv
	end
	
	def get_player_participation_count
		rbxid = params[:rbxid]
		tar_playerid = Player.player_rbxid_to_playerid(rbxid)
		weekid = get_weekid_from_params()[0]
		render :json => {
			:ParticipationCount => WeeklyLeaderboardParticipation.get_count_for_week_and_playerid(weekid, tar_playerid)
		}
	end
	
	def get_player_week_entered_leaderboards
		rbxid = params[:rbxid]
		tar_playerid = Player.player_rbxid_to_playerid(rbxid)
		weekid = get_weekid_from_params()[0]
		
		rtv = []
		WeeklyLeaderboardParticipation.where(
			:weekly_leaderboard_id => WeeklyLeaderboard.get_ids_list_for_week(weekid), 
			:player_id => tar_playerid
		).each { |itr_participation|
			itr_leaderboard = itr_participation.weekly_leaderboard
			rtv << {
				:SongKey => SongDatabase.songkey_for_songdatabase_id(itr_leaderboard.song_database_id),
				:SongIndex => itr_leaderboard.leaderboard_id,
			}
		}
		render :json => rtv
	end
	
	def liveops_get
		rtv = []
		WeeklyLeaderboard.where(:week_id => params[:weekid]).each { |itr|
			rtv << {
				:LeaderboardID => itr.leaderboard_id,
				:SongKey => SongDatabase.songkey_for_songdatabase_id(itr.song_database_id),
				:WeekID => itr.week_id,
				:EntryCost => itr.entry_cost,
				:EntryCostType => itr.entry_cost_type
			}
		}
		render :json => rtv
	end
	
	def create
		verify_password(params[:pw])
		json = JSON.parse(params[:json].to_s)
		weekids = []
		json.each { |itr_leaderboard_json|
			leaderboard_id = itr_leaderboard_json["LeaderboardID"].to_i
			songkey = itr_leaderboard_json["SongKey"].to_i
			week_id = itr_leaderboard_json["WeekID"].to_i
			entry_cost = itr_leaderboard_json["EntryCost"].to_i
			entry_cost_type = itr_leaderboard_json["EntryCostType"].to_i
			
			tar_leaderboard = WeeklyLeaderboard.where(:leaderboard_id => leaderboard_id, :week_id => week_id).first
			if tar_leaderboard == nil
				tar_leaderboard = WeeklyLeaderboard.new()
				tar_leaderboard.leaderboard_id = leaderboard_id
				tar_leaderboard.week_id = week_id
			end
			
			tar_leaderboard.song_database_id = SongDatabase.songdatabase_id_for_songkey(songkey)
			tar_leaderboard.entry_cost = entry_cost
			tar_leaderboard.entry_cost_type = entry_cost_type
			
			tar_leaderboard.save()
			weekids << week_id
		}
		notify_data_updated()
		weekids.to_set.each { |weekid|
			WeeklyLeaderboard.clear_cached_ids_list_for_weekid(weekid)
		}
		
		render :plain => "ok"
	end
	
end