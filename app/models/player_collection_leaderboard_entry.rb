require_dependency 'redisutil'

class PlayerCollectionLeaderboardEntry < ApplicationRecord
	# add_column :player_collection_leaderboard_entries, :category, :integer, :default => 0
	# add_column :player_collection_leaderboard_entries, :value, :integer, :default => 0
	# add_reference :player_collection_leaderboard_entries, :player, foreign_key: true
	# add_index :player_collection_leaderboard_entries, [:player_id, :category], unique: true, name: "collection_leaderboard_entry_category_to_player"
	
	def get_key_for_category 
		return "PCL_sortedset_%d" % [category] 
	end
	
	def register_to_leaderboard
		begin
			$redis_pss.zadd(get_key_for_category(), value, player_id)
		rescue
		end
	end
	
	def get_leaderboard_rank
		rtv = nil
		begin
			rtv = $redis_pss.zrevrank(get_key_for_category(), player_id)
		rescue
		end
		
		if rtv.nil?
			return -1
		end
		return rtv + 1 #redis sorted set is 0 indexed
	end
	
end