require_dependency 'util'
require_dependency 'playerblob'
require_dependency 'guildutil'

class PlayerblobController < ApplicationController
	
	$EXPIRE_TIME = 2.hours
	
	def get_blob
		if params[:rbxid].nil? || params[:spid].nil? || params[:dayid].nil?
			throw "ERR: needs rbxid, spid, dayid" + params.inspect
		end
		
		rbxid = params[:rbxid].to_i
		dayid = params[:dayid].to_i
		weekid = get_week()
		
		if dayid != get_day_id()
			# Error, but don't write log - This sometimes occurs on day transition.
			# Roblox-server-side will retry the web request after some delay (hopefully with the correct dayid)
			render :plain => "ERR: non-matching dayid", status: 500
			return
		end
		
		render :json => {
			:Blob => Playerblob.create_from_stored_for_rbxid_dayid(rbxid, dayid),
			:GuildID => get_rbxid_guildid(rbxid),
			:DayID => dayid,
			:WeekID => weekid
		}
	end
	
	#NOTE: blob is only written to datastore now. still write player and rbxid for guild purposes.
	def get_blob_guild_data_only
		if params[:rbxid].nil?
			throw "ERR: needs rbxid" + params.inspect
		end
		rbxid = params[:rbxid].to_i
		player = Player.find_or_create_by(:rbxid => rbxid)
		if !player.nil? && !params[:rbxname].nil?
			rbxname = params[:rbxname].to_s
			if params[:rbxname].length > 0 then
				if player.rbxname != rbxname then
					player.rbxname = rbxname
					player.save!
				end
			end
		end
		
		render :json => {
			:GuildID => get_rbxid_guildid(rbxid),
			:DayID => get_day_id(),
			:WeekID => get_week()
		}
	end
	
	def sync_blob
		verify_api_password()
		if params[:rbxid].nil? || params[:blob].nil? || params[:spid].nil? || params[:dayid].nil?
			throw "ERR: needs rbxid, blob, spid, dayid"
		end
		
		rbxid = params[:rbxid].to_i
		dayid = params[:dayid].to_i
		
		param_playerblob = Playerblob.create_from_json_str(params[:blob])
		stored_playerblob = Playerblob.create_from_stored_for_rbxid_dayid(rbxid, dayid)
		
		if dayid != get_day_id()
			Playerblob.clear_cache_rbxid(rbxid)
			render :json => { :Ok => false, :Status => 1, :LastModifiedTime => stored_playerblob.LastModifiedTime }
			return
		end
		
		if param_playerblob.LastModifiedTime != stored_playerblob.LastModifiedTime
			Playerblob.clear_cache_rbxid(rbxid)
			ReportEvtController.write_evt(ReportEvent.LAST_MODIFIED_TIME_MISMATCH, param_playerblob.LastModifiedTime, stored_playerblob.LastModifiedTime, params[:blob])
			render :json => { :Ok => false, :Status => 0, :LastModifiedTime => stored_playerblob.LastModifiedTime }
			return
		end
		
		contribution_points = 0
		did_cap_contribution_points = false
		begin
			param_playerblob.validate()
			stored_playerblob.validate()
			
			changelist = stored_playerblob.get_changelist_to_playerblob(param_playerblob)
			if changelist.length > 0 then
				validate_playerblob_changelist(stored_playerblob, param_playerblob, changelist)
				stored_playerblob.apply_changelist_for_day(changelist, dayid)
				Playerblob.__store_to_redis_for_rbxid_dayid(stored_playerblob.UserId, dayid, stored_playerblob)
				
				if $write_playerblob_changelist_enabled
					WritePlayerblobChangelistJob.perform_later(rbxid, symbols_to_strs(changelist))
				end
			end
			
			if !params[:guild_contribution].nil? then
				contribution_points = params[:guild_contribution].to_i
				guildid = get_rbxid_guildid(rbxid)
				weekid = get_week()
				if guildid != $not_in_guild_id then
					# Will still write to PlayerGuildMembershipContribution even if not entered!
					tar_contribution = PlayerGuildMembershipContribution.get_from_rbxid_weekid(rbxid,weekid)
					if tar_contribution != nil then
						if (tar_contribution.contribution_points + contribution_points) > guild_player_contribution_max() then
							did_cap_contribution_points = true
							contribution_points = guild_player_contribution_max() - tar_contribution.contribution_points
						end
						if contribution_points > 0 then
							tar_contribution.contribution_points += contribution_points
							tar_contribution.save!
							PlayerGuildMembership.clear_member_info_from_cached(Player.player_rbxid_to_playerid(rbxid))
							Guild.clear_data_from_cached(guildid)
						end
					end
					
					if contribution_points > 0 and GuildWeekContributionEntry.get_guildid_week_contribution_info_from_cached(guildid, weekid)[:IsEntered] == true then
						tar_entry = GuildWeekContributionEntry.where(:guild_id => guildid, :week_id => weekid).first
						tar_entry.contribution_points_total += contribution_points
						tar_entry.save!
						GuildWeekContributionEntry.clear_entry_from_cached(guildid,weekid)
					end
				else
					contribution_points = 0
				end
			end
			
		rescue Exception => e
			ReportEvtController.write_evt(ReportEvent.PLAYERBLOB_CACHE_VALIDATE_FAIL, rbxid, 0, "%s -- %s" % [e.message, e.backtrace])
			Playerblob.clear_cache_rbxid(rbxid)
			render :json => { :Ok => false, :Status => 2, :LastModifiedTime => stored_playerblob.LastModifiedTime }
			return
		end
		
		rtv_table = { :Ok => true, :Status => 0, :LastModifiedTime => stored_playerblob.LastModifiedTime }
		if contribution_points > 0 then
			rtv_table[:ContributionPoints] = contribution_points
		end
		if did_cap_contribution_points then
			rtv_table[:DidCapContributionPoints] = true
		end
		render :json => rtv_table
	end
	
	def sync_blob_guild_data_only
		verify_api_password()
		if params[:rbxid].nil?
			throw "ERR: needs rbxid"
		end
		
		rbxid = params[:rbxid].to_i
		
		contribution_points = 0
		did_cap_contribution_points = false
		if !params[:guild_contribution].nil? then
			contribution_points = params[:guild_contribution].to_i
			guildid = get_rbxid_guildid(rbxid)
			weekid = get_week()
			if guildid != $not_in_guild_id then
				# Will still write to PlayerGuildMembershipContribution even if not entered!
				tar_contribution = PlayerGuildMembershipContribution.get_from_rbxid_weekid(rbxid,weekid)
				if tar_contribution != nil then
					if (tar_contribution.contribution_points + contribution_points) > guild_player_contribution_max() then
						did_cap_contribution_points = true
						contribution_points = guild_player_contribution_max() - tar_contribution.contribution_points
					end
					if contribution_points > 0 then
						tar_contribution.contribution_points += contribution_points
						tar_contribution.save!
						PlayerGuildMembership.clear_member_info_from_cached(Player.player_rbxid_to_playerid(rbxid))
						Guild.clear_data_from_cached(guildid)
					end
				end
				
				if contribution_points > 0 and GuildWeekContributionEntry.get_guildid_week_contribution_info_from_cached(guildid, weekid)[:IsEntered] == true then
					tar_entry = GuildWeekContributionEntry.where(:guild_id => guildid, :week_id => weekid).first
					tar_entry.contribution_points_total += contribution_points
					tar_entry.save!
					GuildWeekContributionEntry.clear_entry_from_cached(guildid,weekid)
				end
			else
				contribution_points = 0
			end
		end
		
		rtv_table = { :Ok => true, :Status => 0, :LastModifiedTime => 0 }
		if contribution_points > 0 then
			rtv_table[:ContributionPoints] = contribution_points
		end
		if did_cap_contribution_points then
			rtv_table[:DidCapContributionPoints] = true
		end
		render :json => rtv_table
	end
	
	def sync_blob_ab
		verify_api_password()
		if params[:rbxid_a].nil? || params[:blob_a].nil? || params[:rbxid_b].nil? || params[:blob_b].nil? || params[:dayid].nil?
			throw "Err: missing params"
		end
		dayid = params[:dayid].to_i
		
		rbxid_a = params[:rbxid_a].to_i
		rbxid_b = params[:rbxid_b].to_i
		param_playerblob_a = Playerblob.create_from_json_str(params[:blob_a])
		stored_playerblob_a = Playerblob.create_from_stored_for_rbxid_dayid(rbxid_a, dayid)
		param_playerblob_b = Playerblob.create_from_json_str(params[:blob_b])
		stored_playerblob_b = Playerblob.create_from_stored_for_rbxid_dayid(rbxid_b, dayid)
		if dayid != get_day_id()
			Playerblob.clear_cache_rbxid(rbxid_a)
			Playerblob.clear_cache_rbxid(rbxid_b)
			render :json => { :Ok => false, :Status => 1, :LastModifiedTimeA => stored_playerblob_a.LastModifiedTime, :LastModifiedTimeB => stored_playerblob_b.LastModifiedTime }
			return
		end
		if param_playerblob_a.LastModifiedTime != stored_playerblob_a.LastModifiedTime
			Playerblob.clear_cache_rbxid(rbxid_a)
			Playerblob.clear_cache_rbxid(rbxid_b)
			ReportEvtController.write_evt(ReportEvent.LAST_MODIFIED_TIME_MISMATCH, param_playerblob_a.LastModifiedTime, stored_playerblob_a.LastModifiedTime, params[:blob_a])
			render :json => { :Ok => false, :Status => 0, :LastModifiedTimeA => stored_playerblob_a.LastModifiedTime, :LastModifiedTimeB => stored_playerblob_b.LastModifiedTime }
			return
		end
		if param_playerblob_b.LastModifiedTime != stored_playerblob_b.LastModifiedTime
			Playerblob.clear_cache_rbxid(rbxid_a)
			Playerblob.clear_cache_rbxid(rbxid_b)
			ReportEvtController.write_evt(ReportEvent.LAST_MODIFIED_TIME_MISMATCH, param_playerblob_b.LastModifiedTime, stored_playerblob_b.LastModifiedTime, params[:blob_b])
			render :json => { :Ok => false, :Status => 0, :LastModifiedTimeA => stored_playerblob_a.LastModifiedTime, :LastModifiedTimeB => stored_playerblob_b.LastModifiedTime }
			return
		end
		
		begin
			param_playerblob_a.validate()
			stored_playerblob_a.validate()
			param_playerblob_b.validate()
			stored_playerblob_b.validate()
			
			changelist_a = stored_playerblob_a.get_changelist_to_playerblob(param_playerblob_a)
			changelist_b = stored_playerblob_b.get_changelist_to_playerblob(param_playerblob_b)
			
			validate_playerblob_changelist(stored_playerblob_a, param_playerblob_a, changelist_a)
			validate_playerblob_changelist(stored_playerblob_b, param_playerblob_b, changelist_b)
			ActiveRecord::Base.transaction do
				stored_playerblob_a.apply_changelist_for_day(changelist_a, dayid)
				stored_playerblob_b.apply_changelist_for_day(changelist_b, dayid)
				Playerblob.__store_to_redis_for_rbxid_dayid(stored_playerblob_a.UserId, dayid, stored_playerblob_a)
				Playerblob.__store_to_redis_for_rbxid_dayid(stored_playerblob_b.UserId, dayid, stored_playerblob_b)
			end
			
			if $write_playerblob_changelist_enabled
				WritePlayerblobChangelistJob.perform_later(rbxid_a, symbols_to_strs(changelist_a))
				WritePlayerblobChangelistJob.perform_later(rbxid_b, symbols_to_strs(changelist_b))
			end
			
		rescue Exception => e
			ReportEvtController.write_evt(ReportEvent.PLAYERBLOB_CACHE_VALIDATE_FAIL, rbxid_a, rbxid_b, "%s -- %s" % [e.message, e.backtrace])
			Playerblob.clear_cache_rbxid(rbxid_a)
			Playerblob.clear_cache_rbxid(rbxid_b)
			render :json => { :Ok => false, :Status => 2, :LastModifiedTimeA => stored_playerblob_a.LastModifiedTime, :LastModifiedTimeB => stored_playerblob_b.LastModifiedTime }
			return
		end
		
		render :json => { :Ok => true, :Status => 0, :LastModifiedTimeA => stored_playerblob_a.LastModifiedTime, :LastModifiedTimeB => stored_playerblob_b.LastModifiedTime }
	end
	
	def validate_playerblob_changelist(stored_playerblob, param_playerblob, changelist)
		if param_playerblob.UserId != stored_playerblob.UserId
			throw "sync_blob UserId(%d, %d) not matching" % [param_playerblob.UserId, stored_playerblob.UserId]
		end
		
		if param_playerblob.TutorialStage < stored_playerblob.TutorialStage
			throw "sync_blob UserId(%d) decreasing TutorialStage" % [param_playerblob.UserId]
		end
		
		# if param_playerblob.OwnedEquipment.length == 0 && stored_playerblob.OwnedEquipment.length >= 1
		# 	throw "sync_blob UserId(%d) OwnedEquipment set count to 0" % [param_playerblob.UserId]
		# end
		
		def changelist_should_remove(itr)
			if itr[:Target].nil? && itr[:Property] == :Banned then
				return true
			end
			return false
		end
		changelist.delete_if { |itr| changelist_should_remove(itr) }
		
		dayid = get_day_id()
		Playerblob.INSTANCE_VAR_TO_MODEL_TYPE().each { |instance_var, model_type|
			model_type.validate_playerblob_changelist(stored_playerblob, param_playerblob, changelist, dayid)
		}
	end
end