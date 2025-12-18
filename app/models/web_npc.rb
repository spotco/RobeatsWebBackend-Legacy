class WebNpc < ApplicationRecord
	
	# int purchase_tier
	# string unfiltered_message
	# string filtered_message
	# bool approved
	# bool blocked
	# int dance_id (can be null)
	
	# int like_count
	# int comment_count
	# bool disable_comments
	
	belongs_to :player
	has_many :web_npc_visits, dependent: :destroy
	
	def to_table(tar_player = nil)
		player_rbxname = "?"
		player_rbxid = 0
		
		if tar_player.nil?
			tar_player = self.player
		end
		
		if !tar_player.nil?
			player_rbxname = tar_player.rbxname
			player_rbxid = tar_player.rbxid
		end
		
		out_dance_id = 0
		if self.dance_id.is_a?(Integer)
			out_dance_id = self.dance_id
		end
		
		out_like_count = 0
		if self.like_count.is_a?(Integer)
			out_like_count = self.like_count
		end
		
		out_comment_count = 0
		if self.comment_count.is_a?(Integer)
			out_comment_count = self.comment_count
		end
		
		out_disable_comments = false
		if self.disable_comments.is_a?(Boolean)
			out_disable_comments = self.disable_comments
		end
		
		return {
			:WebNPCID => self.id,
			:Name => player_rbxname,
			:UserID => player_rbxid,
			:Message => self.filtered_message,
			:Tier => self.purchase_tier,
			:DanceID => out_dance_id,
			:CreatedAt => self.created_at.to_i,
			:LikeCount => out_like_count,
			:CommentCount => out_comment_count,
			:DisableComments => out_disable_comments
		}
	end
	
end
