class WritePlayerLoginEvtJob < ApplicationJob
	queue_as :default

	def perform(rbxid, rbxname)
		tar_player = Player.where(:id => Player.player_rbxid_to_playerid(rbxid)).first
		if tar_player.nil? then return end
		
		if tar_player.rbxname != rbxname
			tar_player.rbxname = rbxname
			tar_player.save()
		end
		
		#TODO: write login event to logs
		#neu_login_evt = tar_player.player_login_events.new()
		#if !neu_login_evt.valid? then throw neu_login_evt.errors.full_messages end
		#neu_login_evt.save()
	end
end
