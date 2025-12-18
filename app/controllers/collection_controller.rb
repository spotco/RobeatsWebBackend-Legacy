require_dependency 'util'
require_dependency 'redisutil'

class CollectionController < ApplicationController
	
	def key_playerid_category(player_id, category) return "collectionvalue_playerid(%d)_category(%d)" % [player_id, category] end
	def cached_playerid_category_value_matches_existing(player_id, category, value) return redis_get_int(key_playerid_category(player_id,category)) == value end
	def write_cached_playerid_category_value(player_id, category, value) redis_set(key_playerid_category(player_id,category), value, 2.days) end
	
	def register_to_leaderboard
		verify_api_password()
		
		# {
		# 	PlayerID = _playerid;
		# 	PlayerName = _playername;
		# 	OverallPointAmount = _overall_point_amount;
		# 	TypeToPointAmount = _type_to_point_amount:get_table();
		# 	Timestamp = _timestamp;
		# }
		
		entry_data = JSON.parse(params[:entry_data].to_s, {:symbolize_names => true})
		
		type_to_point_amount = {}
		(0..entry_data[:TypeToPointAmount].length).each { |index|
			type_to_point_amount[index+1] = entry_data[:TypeToPointAmount][index] 
		}
		type_to_point_amount[0] = entry_data[:OverallPointAmount]
		
		player = Player.where(:rbxid => entry_data[:PlayerID]).first
		if player.nil? then throw "PlayerID" end
			
		player_id = player.id
		type_to_point_amount.each {|category,value|
			if cached_playerid_category_value_matches_existing(player_id, category, value) != true then
				entry = PlayerCollectionLeaderboardEntry.find_or_create_by(:player_id => player_id, :category => category)
				if entry.value != value then
					entry.value = value
					entry.register_to_leaderboard()
					entry.save!
					write_cached_playerid_category_value(player_id, category, value)
				end
			end
		}
		
		render :plain => "ok"
	end
	
	def check_leaderboard_ranks
		player = Player.where(:rbxid => params[:rbxid]).first
		if player.nil? then throw "PlayerID" end
		player_id = player.id
		
		overall_rank = -1
		category_ranks = []
		(0..6).each { |category|
			entry = PlayerCollectionLeaderboardEntry.new
			entry.player_id = player_id
			entry.category = category
			
			rank_val = entry.get_leaderboard_rank()
			
			if category == 0 then
				overall_rank = rank_val
			else
				category_ranks << rank_val
			end
		}
		render :json => {
			:OverallRank => overall_rank,
			:Category => category_ranks
		}
	end
	
end
