require_dependency 'util'
require_dependency 'mongoutil'

$moderation_password = ""

class ModerationController < ApplicationController
	def moderation_view
		render :template => "moderation"
	end
	
	def verify_moderation_password
		if params[:pw] != $moderation_password then
			throw "invalid moderation password"
		end
	end
	
	def get_playerblob
		verify_moderation_password()
		tar_player = nil
		if String(params[:rbxname]).length > 0 then
			rbxname = params[:rbxname].to_s
			tar_player = Player.where(:rbxname => rbxname).first
			if tar_player.nil? then
				throw "Player not found name(%s)" % [rbxname]
				return
			end
		elsif String(params[:rbxid]).length > 0 then
			rbxid = params[:rbxid].to_i
			tar_player = Player.where(:rbxid => rbxid).first
			if tar_player.nil? then
				throw "Player not found id(%s)" % [rbxid]
				return
			end
		end
		if tar_player.nil? then
			throw "playername not found"
		end
		dayid = get_day_id()
		rtv = JSON.parse(Playerblob.create_from_stored_for_rbxid_dayid(tar_player.rbxid, dayid).to_json_str(), {:symbolize_names => true})
		rtv[:Notes] = tar_player.notes
		render :json => rtv
	end
	
	def apply_change
		verify_moderation_password()
		rbxid = params[:rbxid].to_i
		tar_player = Player.where(:rbxid => rbxid).first
		if tar_player.nil? then throw "player not found" end
		
		rtv_msg = ""
		write_json = JSON.parse(params[:json].to_s, {:symbolize_names => true})
		if tar_player.coin_currency != write_json[:CoinCurrency] then
			rtv_msg += "CoinCurrency(%d) " % [write_json[:CoinCurrency] - tar_player.coin_currency]
			tar_player.coin_currency = write_json[:CoinCurrency]
		end
		if tar_player.star_currency != write_json[:StarCurrency] then
			rtv_msg += "StarCurrency(%d) " % [write_json[:StarCurrency] - tar_player.star_currency]
			tar_player.star_currency = write_json[:StarCurrency]
		end
		if tar_player.vip_day != write_json[:VIPDay] then
			rtv_msg += "VIPDay(%d) " % [write_json[:VIPDay] - tar_player.vip_day]
			tar_player.vip_day = write_json[:VIPDay]
		end
		if tar_player.banned != write_json[:Banned] then
			rtv_msg += "Banned(%s) " % [write_json[:Banned]]
			tar_player.banned = write_json[:Banned]
		end
		if tar_player.warning != write_json[:Warning] then
			rtv_msg += "Warning(%s) " % [write_json[:Warning]]
			tar_player.warning = write_json[:Warning]
		end
		if tar_player.notes != write_json[:Notes] then
			rtv_msg += "Notes(%s) " % [write_json[:Notes]]
			tar_player.notes = write_json[:Notes]
		end
		
		wrote_any_titles = false
		write_json[:TitlesToAdd].each { |title_id|
			tar_element = PlayerTitle.find_or_create_by(
				:player_id => tar_player.id, 
				:title_database_id => TitleDatabase.database_id_for_title_id(title_id.to_i)
			)
			if !tar_element.valid? then throw tar_element.errors.full_messages end
			tar_element.save()
			wrote_any_titles = true
			rtv_msg += "AddTitle(%s) " % [TitleDatabase.where(:title_id => title_id).first.name]
		}
		tar_player.last_modified = Time.now.to_i
		
		if !tar_player.valid?
			throw tar_player.errors.full_messages
		end
		
		tar_player.save()
		redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(tar_player.rbxid,get_day_id()));
		if wrote_any_titles then
			redis_del(PlayerTitle.cache_partial_key_for_rbxid(tar_player.rbxid))
		end
		
		mdb_moderation_log_write(request.remote_ip, tar_player.rbxname, tar_player.rbxid, rtv_msg)
		render :json => {
			:IP => request.remote_ip,
			:Success => true,
			:Time => Time.now,
			:Message => rtv_msg
		}
	end
	
	def get_log
		rtv = []
		begin
			mdb_moderation_log().find().sort({created_at: -1}).limit(100).each { |itr|
				rtv.unshift({
					:CreatedAt => itr["created_at"],
					:IP => itr["ip"],
					:RBXName => itr["rbxname"],
					:RBXID => itr["rbxid"],
					:Message => itr["message"]
				})
			}
		rescue Exception => e
			rtv.unshift({
				:CreatedAt => "",
				:IP => "",
				:RBXName => "",
				:RBXID => "",
				:Message => "Could not connect to mdb_moderation_log"
			})
		end
		render :json => rtv
	end
	
	def get_mdb_history
		verify_moderation_password()
		rbxid = params[:rbxid].to_i
		evtid = params[:evtid].to_i
		tar_player = Player.where(:rbxid => rbxid).first
		if tar_player.nil? then throw "player not found" end
		
		rtv = []
		begin
			mdb_report_event().find({
				"evtid": evtid,
				"$or" => [ { "param1": rbxid }, { "param2": rbxid } ] 
			}).each { |itr|
				p1 = Player.where(:rbxid => itr["param1"]).last
				p2 = Player.where(:rbxid => itr["param2"]).last
				msg = "P1(%s)<%s>[Banned: %s] P2(%s)<%s>[Banned: %s] Time(%s) Trade(%s)" % [p1.rbxname, p1.rbxid, p1.banned.to_s, p2.rbxname, p2.rbxid, p2.banned.to_s, itr["created_at"], itr["errstr"]]
				rtv << msg
			}
		rescue Exception => e
			rtv << "ERROR: could not load mdb_report_event"
		end
		render :json => rtv
	end
end