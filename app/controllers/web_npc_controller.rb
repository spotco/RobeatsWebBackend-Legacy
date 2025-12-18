class WebNpcController < ApplicationController

def create
	verify_api_password()

	rbxid = params[:rbxid].to_i
	purchase_tier = params[:purchase_tier].to_i
	unfiltered_message = params[:unfiltered_message].to_s
	filtered_message = params[:filtered_message].to_s
	dance_id = params[:selected_dance_id].to_i

	if rbxid.nil? || purchase_tier.nil? || unfiltered_message.nil? || filtered_message.nil?
		throw "webnpc_create param nil"
	end

	tar_player = Player.where(:rbxid => rbxid).first
	if tar_player.nil?
		throw "tar_player is nil"
	end

	neu_webnpc = WebNpc.new()
	neu_webnpc.purchase_tier = purchase_tier
	neu_webnpc.unfiltered_message = unfiltered_message
	neu_webnpc.filtered_message = filtered_message
	if params[:autoapprove].nil?
		neu_webnpc.approved = false
	else
		neu_webnpc.approved = true
	end
	neu_webnpc.blocked = false
	neu_webnpc.player = tar_player
	neu_webnpc.dance_id = dance_id

	if neu_webnpc.valid? == false
		throw neu_webnpc.errors.full_messages
	end

	neu_webnpc.save()

	render :json => {
		:WebNPCID => neu_webnpc.id,
		:Name => tar_player.rbxname,
		:UserID => tar_player.rbxid,
		:Message => filtered_message,
		:Tier => purchase_tier,
		:DanceID => dance_id
	}
end

@@webnpc_get_last_time = Time.at(0)
@@webnpc_get_cached = []

def get
	@added_webnpcids = {}
	@added_webnpcids_list = []
	webnpc_count = WebNpc.count
	@tier2_count = 0
	@tier3_count = 0
	@rtv = []

	if (Time.now - @@webnpc_get_last_time).to_f < 120
		render :json => @@webnpc_get_cached
		return
	end

	def add_webnpc_to_rtv(itr)
		player = itr.player
		if itr.purchase_tier == 2
			@tier2_count = @tier2_count + 1
		end
		if itr.purchase_tier == 3
			@tier3_count = @tier3_count + 1
		end
		@added_webnpcids[itr.id] = true
		@added_webnpcids_list << itr.id
		
		@rtv << itr.to_table(player)
	end

	webnpc_query = WebNpc.where(:approved => true).where(:blocked => false).order("created_at DESC")
	webnpc_query.limit(20).each { |itr|
		add_webnpc_to_rtv(itr)
	}

	random_ids = []
	10.times {
		random_ids << rand(webnpc_count)
	}

	webnpc_query.where(:id => random_ids).each { |itr|
		if @added_webnpcids[itr.id] != true
			add_webnpc_to_rtv(itr)
		end
	}

	min_t2 = 5
	if @tier2_count < min_t2
		webnpc_query.where(:purchase_tier => 2).limit(5).each { |itr|
			if @added_webnpcids[itr.id] != true
				add_webnpc_to_rtv(itr)
				if @tier2_count >= min_t2
					break
				end
			end
		}
	end

	min_t3 = 3
	if @tier3_count < min_t3
		webnpc_query.where(:purchase_tier => 3).limit(5).each { |itr|
			if @added_webnpcids[itr.id] != true
				add_webnpc_to_rtv(itr)
				if @tier3_count >= min_t3
					break
				end
			end
		}
	end

	@@webnpc_get_last_time = Time.now
	@@webnpc_get_cached = @rtv

	render :json => @rtv
end

def get_visited
	rbxid = params[:rbxid].to_i
	tar_player = Player.where(:rbxid => rbxid).first
	if tar_player.nil?
		throw "tar_player is nil"
	end

	rtv = {}
	params[:test_list].each { |webnpcid_s|
		webnpcid_i = webnpcid_s.to_i
		found = WebNpcVisit.joins(:web_npc)
			.where("web_npc_visits.player_id = ?", tar_player.id)
			.where("web_npcs.id = ?", webnpcid_i)
			.first

		if found != nil
			rtv[webnpcid_s] = found.visited
		else
			rtv[webnpcid_i] = false
		end
	}
	render :json => rtv
end

def visit
	rbxid = params[:rbxid].to_i
	webnpcid = params[:webnpcid].to_i

	tar_player = Player.where(:rbxid => rbxid).first
	if tar_player.nil?
		throw "tar_player is nil"
	end

	tar_webnpc = WebNpc.where(:id => webnpcid).first
	if tar_webnpc.nil?
		throw "tar_webnpc is nil"
	end

	tar_visit = WebNpcVisit.where(:player_id => tar_player.id).where(:web_npc_id => tar_webnpc.id).first

	if tar_visit == nil
		tar_visit = WebNpcVisit.new()
		tar_visit.player = tar_player
		tar_visit.web_npc = tar_webnpc
		tar_visit.visited = false
		if tar_visit.valid? == false
			throw tar_visit.errors.full_messages
		end
	end

	if tar_visit.visited == true
		throw "already visited"
	end

	tar_visit.visited = true
	tar_visit.save()

	render :plain => "ok"
end

def get_unmoderated
	rtv = []
	WebNpc.where(:approved => false).where(:blocked => false).order("created_at ASC").limit(100).each { |itr|
		rtv << {
			:Name => itr.player.rbxname,
			:Tier => itr.purchase_tier,
			:FilteredMessage => itr.filtered_message,
			:UnfilteredMessage => itr.unfiltered_message,
			:WebNPCID => itr.id,
			:Date => itr.created_at
		}
	}

	render :json =>rtv
end

def batch_moderate_action
	verify_password(params[:pw])
	
	moderate_list = JSON.parse(params[:moderate_list], {:symbolize_names => true})
	moderate_list.each { |itr|
		webnpc_id = itr[:webnpcid].to_i
		replace_text = itr[:replace_text]
		
		tar_web_npc = WebNpc.where(:id => webnpc_id).first
		if !replace_text.nil? then
			tar_web_npc.filtered_message = replace_text
		end
		tar_web_npc.approved = true
		tar_web_npc.save()
	}
	render :plain => "ok"
end

# def moderate_action
# 	verify_password(params[:pw])
# 
# 	tar_web_npc = WebNpc.where(:id => params[:webnpcid].to_i).first
# 	if tar_web_npc == nil
# 		throw "cannot find webnpc"
# 	end
# 
# 	moderation_action = params[:moderation_action]
# 	if moderation_action == "approve"
# 		tar_web_npc.filtered_message = params[:text]
# 
# 	elsif moderation_action == "block"
# 		tar_web_npc.blocked = true
# 
# 	else
# 		throw "unknown action"
# 
# 	end
# 
# 	tar_web_npc.approved = true
# 	tar_web_npc.save()
# 
# 	render :plain => "ok"
# end

def display
	render :template => "webnpc"
end

def get_player_webnpcs
	rbxid = params[:rbxid].to_i
	limit = 100
	page_offset = 0
	
	rtv = []
	
	player = Player.where(:rbxid => rbxid).first
	if !player.nil?
		tar_playerid = player.id
		WebNpc.where(:player_id => tar_playerid).limit(limit).offset(page_offset).order(:id => :desc).each { |itr_web_npc|
			rtv << itr_web_npc.to_table(player)
		}
	end
	render :json => rtv
end

def increment_like_count
	verify_api_password()
	
	webnpc_id = params[:webnpcid].to_i
	tar_web_npc = WebNpc.where(:id => webnpc_id).first
	if !tar_web_npc.nil?
		if tar_web_npc.like_count.nil?
			tar_web_npc.like_count = 0
		end
		tar_web_npc.like_count = tar_web_npc.like_count + 1
		tar_web_npc.save()
	end
	
	render :json => { "ok" => true }
end

def increment_comment_count
	verify_api_password()
	
	webnpc_id = params[:webnpcid].to_i
	tar_web_npc = WebNpc.where(:id => webnpc_id).first
	if !tar_web_npc.nil?
		if tar_web_npc.comment_count.nil?
			tar_web_npc.comment_count = 0
		end
		tar_web_npc.comment_count = tar_web_npc.comment_count + 1
		tar_web_npc.save()
	end
	
	render :json => { "ok" => true }
end

def set_disable_comments
	verify_api_password()
	
	webnpc_id = params[:webnpcid].to_i
	disable_comments = params[:disable_comments].to_b
	tar_web_npc = WebNpc.where(:id => webnpc_id).first
	if !tar_web_npc.nil?
		tar_web_npc.disable_comments = disable_comments
		tar_web_npc.save()
	end
	
	render :json => { "ok" => true }
end

end
