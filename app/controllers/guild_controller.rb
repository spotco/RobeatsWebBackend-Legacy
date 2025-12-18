require_dependency 'util'
require_dependency 'guildutil'

class GuildController < ApplicationController
	
	def create
		verify_api_password()
		if params[:rbxid].nil? || params[:name].nil?
			throw "ERR: missing params"
		end
		
		creator_player = Player.where(:rbxid => params[:rbxid].to_i).first
		if creator_player.nil?
			throw "ERR: invalid creator player"
		end
		
		if !creator_player.player_guild_membership.nil?
			throw "ERR: player in guild"
		end
		
		neu_guild = Guild.new()
		neu_guild.name = params[:name].to_s
		if neu_guild.valid? == false
			throw neu_guild.errors.full_messages
		end
		neu_guild.save!
		
		neu_player_guild_membership = PlayerGuildMembership.new()
		neu_player_guild_membership.rank = 0 #Owner
		neu_player_guild_membership.guild_id = neu_guild.id
		neu_player_guild_membership.player_id = creator_player.id
		if neu_player_guild_membership.valid? == false
			throw neu_player_guild_membership.errors.full_messages
		end
		neu_player_guild_membership.save!
		
		update_rbxid_guildid(creator_player.rbxid, neu_player_guild_membership)
		
		render :json => Guild.get_guild_data_from_cached(neu_guild.id)
	end
	
	def get_data
		verify_api_password()
		if params[:guildid].nil? then throw "ERR: missing params" end
		guildid = params[:guildid].to_i
		render :json => Guild.get_guild_data_from_cached(guildid)
	end
	
	def update_info
		verify_api_password()
		if params[:guildid].nil? or params[:info].nil? then throw "ERR: missing params" end
		
		guildid = params[:guildid].to_i
		tar_guild = Guild.where(:id => guildid).first
		if tar_guild.nil? then throw "ERR: cannot find guild" end
		update_info = params[:info]
		
		if update_info[:Icon] != tar_guild.icon then
			tar_guild.icon = update_info[:Icon]
		end
		
		if update_info[:Message] != tar_guild.message then
			tar_guild.message = update_info[:Message]
		end
		
		tar_guild.save!
		Guild.clear_guild_info_from_cached(guildid)
		Guild.clear_data_from_cached(guildid)
		render :json => Guild.get_guild_data_from_cached(guildid)
	end
	
	def edit_member_rank
		verify_api_password()
		if params[:guildid].nil? or params[:editor_rbxid].nil? or params[:target_rbxid].nil? or params[:tar_rank].nil? then throw "ERR: missing params" end
		
		expected_guildid = params[:guildid].to_i
		editor_id = Player.player_rbxid_to_playerid(params[:editor_rbxid].to_i)
		target_id = Player.player_rbxid_to_playerid(params[:target_rbxid].to_i)
		tar_rank = params[:tar_rank].to_i
		
		editor_membership = PlayerGuildMembership.where(:player_id => editor_id).first
		target_membership = PlayerGuildMembership.where(:player_id => target_id).first
		if editor_membership.nil? or target_membership.nil? then throw "ERR: edit_member_rank editor or target membership not found" end
		if editor_membership.guild_id != target_membership.guild_id then throw "ERR: edit_member_rank editor and target not same guild" end
		guildid = editor_membership.guild_id
		
		if guildid != expected_guildid then throw "ERR: edit_member_rank does not match expected guildid" end
		
		target_membership.rank = tar_rank
		target_membership.save!
		PlayerGuildMembership.clear_member_info_from_cached(target_id)
		
		if tar_rank == 0 then
			editor_membership.rank = 1
			editor_membership.save!
			PlayerGuildMembership.clear_member_info_from_cached(editor_id)
		end
		
		Guild.clear_data_from_cached(guildid)
		render :json => Guild.get_guild_data_from_cached(guildid)
	end
	
	def change_name
		verify_api_password()
		if params[:guildid].nil? or params[:name].nil? or params[:cost].nil? then throw "ERR: missing params" end
		
		guildid = params[:guildid].to_i
		cost = params[:cost].to_i
		if cost < 0 then throw "ERR: invalid cost" end
		
		new_name = params[:name].to_s
		tar_guild = Guild.where(:id => guildid).first
		if tar_guild.nil? then throw "ERR: cannot find guild" end
		
		if cost > tar_guild.star_currency then throw "ERR: Not enough currency" end
			
		tar_guild.star_currency = tar_guild.star_currency - cost	
		tar_guild.name = new_name
		tar_guild.save!
		
		Guild.clear_guild_info_from_cached(guildid)
		Guild.clear_data_from_cached(guildid)
		render :json => { :Ok => true, :Status => 0, :Message => "", :GuildData => Guild.get_guild_data_from_cached(guildid) }
	end
			
	def remove_member
		verify_api_password()
		if params[:guildid].nil? or params[:target_rbxid].nil? then throw "ERR: missing params" end
		
		expected_guildid = params[:guildid].to_i
		target_rbxid = params[:target_rbxid].to_i
		target_id = Player.player_rbxid_to_playerid(target_rbxid)
		
		target_membership = PlayerGuildMembership.where(:player_id => target_id).first
		if target_membership.nil? then throw "ERR: remove_member target membership not found" end
		guildid = target_membership.guild_id
		
		if guildid != expected_guildid then throw "ERR: remove_member does not match expected guildid" end
		
		weekid = get_week()
		target_guild_week_contribution_entry = GuildWeekContributionEntry.where(:guild_id => guildid, :week_id => weekid).first
		if !target_guild_week_contribution_entry.nil? then
			target_membership_contribution = PlayerGuildMembershipContribution.where(:player_guild_membership_id => target_membership.id, :week_id => weekid).first
			if !target_membership_contribution.nil? then
				target_guild_week_contribution_entry.contribution_points_total -= target_membership_contribution.contribution_points
				target_guild_week_contribution_entry.save!
			end
		end
		
		target_rank = target_membership.rank
		target_membership.destroy()
		
		if target_rank == 0 then
			all_transfer_targets = PlayerGuildMembership.where(:guild_id => guildid, :rank => 1)
			if all_transfer_targets.count == 0 then
				all_transfer_targets = PlayerGuildMembership.where(:guild_id => guildid)
			end
			first_player = all_transfer_targets.first
			if !first_player.nil? then
				first_player.rank = 0
				first_player.save!
				PlayerGuildMembership.clear_member_info_from_cached(first_player.player_id) #MAKE SURE THIS IS Player.id!!! (not PlayerGuildMembership.id)
			end
		end
		
		PlayerGuildMembershipContribution.clear_id_from_rbxid_weekid(target_rbxid,get_week())
		clear_rbxid_guildid(target_rbxid)
		GuildWeekContributionEntry.clear_entry_from_cached(guildid,weekid)
		PlayerGuildMembership.clear_member_info_from_cached(target_id)
		Guild.clear_guild_playerid_list_from_cached(guildid)
		Guild.clear_data_from_cached(guildid)
		render :json => Guild.get_guild_data_from_cached(guildid)
	end
	
	def add_member
		verify_api_password()
		if params[:target_rbxid].nil? or params[:guildid].nil? then throw "ERR: missing params" end
		
		target_player = Player.where(:rbxid => params[:target_rbxid].to_i).first
		
		if PlayerGuildMembership.where(:player_id => target_player.id).count > 0 then throw "ERR: already in guild" end
			
		guildid = params[:guildid].to_i
		target_guild = Guild.where(:id => guildid).first
		if target_guild.nil? then throw "ERR: guild not found" end
			
		if PlayerGuildMembership.where(:guild_id => guildid).count >= 25 then throw "ERR: at max members" end
			
		neu_player_guild_membership = PlayerGuildMembership.new()
		neu_player_guild_membership.rank = 2 #Member
		neu_player_guild_membership.guild_id = target_guild.id
		neu_player_guild_membership.player_id = target_player.id
		neu_player_guild_membership.joined_weekid = get_week()
		if neu_player_guild_membership.valid? == false
			throw neu_player_guild_membership.errors.full_messages
		end
		neu_player_guild_membership.save!
		
		update_rbxid_guildid(target_player.rbxid, neu_player_guild_membership)
		Guild.clear_guild_playerid_list_from_cached(guildid)
		Guild.clear_data_from_cached(guildid)
		render :json => Guild.get_guild_data_from_cached(guildid)
	end
	
	def add_star_currency
		verify_api_password()
		if params[:guildid].nil? or params[:amount].nil? then throw "ERR: missing params" end
		guildid = params[:guildid].to_i
		target_guild = Guild.where(:id => guildid).first
		if target_guild.nil? then throw "ERR: guild not found" end
			
		change_amount = params[:amount].to_i
		if target_guild.star_currency + change_amount < 0 then
			render :json => { :Ok => false, :Status => 1, :GuildData => Guild.get_guild_data_from_cached(guildid) }
			return
		end
		
		weekid = get_week()
		
		target_guild.star_currency = target_guild.star_currency + change_amount
		target_guild.save!
		
		Guild.clear_data_from_cached(guildid)
		GuildWeekContributionEntry.clear_entry_from_cached(guildid,weekid)
		render :json => { :Ok => true, :Status => 0, :GuildData => Guild.get_guild_data_from_cached(guildid)  }
	end
	
	def create_guild_week_contribution_entry
		verify_api_password()
		if params[:guildid].nil? or params[:weekid].nil? or params[:selected_color].nil? or params[:expected_star_currency_count].nil? then throw "ERR: missing params" end
			
		weekid = params[:weekid].to_i
			
		if weekid != get_week() then
			render :json => { :Ok => false, :Status => 1, :Message => "Week does not match", :GuildData => Guild.get_guild_data_from_cached(guildid) }
			return
		end
		
		guildid = params[:guildid].to_i
		selected_color = params[:selected_color].to_i
		target_guild = Guild.where(:id => guildid).first
		if target_guild.nil? then throw "ERR: guild not found" end
		if selected_color < 0 or selected_color > 4 then throw "ERR: invalid color" end
		
		if target_guild.star_currency < params[:expected_star_currency_count].to_i then
			render :json => { :Ok => false, :Status => 2, :Message => "Guild unexpected star count", :GuildData => Guild.get_guild_data_from_cached(guildid) }
			return
		end
		
		existing_entries = GuildWeekContributionEntry.where(:guild_id => guildid, :week_id => weekid)
		if existing_entries.count > 0 then
			render :json => { :Ok => false, :Status => 3, :Message => "Guild already has an entry for this week", :GuildData => Guild.get_guild_data_from_cached(guildid) }
			return
		end
		
		current_contribution_points = 0
		target_guild.player_guild_membership.each { |itr_membership|
			itr_rbxid = Player.playerid_to_rbxid(itr_membership.player_id)
			itr_membership_contribution = PlayerGuildMembershipContribution.get_from_rbxid_weekid(itr_rbxid, weekid)
			if !itr_membership_contribution.nil? then
				current_contribution_points += itr_membership_contribution.contribution_points
			end
		}
		
		neu_guild_week_contribution_entry = GuildWeekContributionEntry.new()
		neu_guild_week_contribution_entry.guild_id = guildid
		neu_guild_week_contribution_entry.week_id = weekid
		neu_guild_week_contribution_entry.selected_color = selected_color
		neu_guild_week_contribution_entry.contribution_points_total = current_contribution_points
		if !neu_guild_week_contribution_entry.valid?
			throw neu_guild_week_contribution_entry.errors.full_messages
		end
		neu_guild_week_contribution_entry.save!
		
		GuildController.clear_cache_contribution_leaderboard_status(guildid)
		Guild.clear_data_from_cached(guildid)
		GuildWeekContributionEntry.clear_entry_from_cached(guildid,weekid)
		render :json => { :Ok => true, :Status => 0, :Message => "", :GuildData => Guild.get_guild_data_from_cached(guildid) }
	end
	
	def add_bonus_entry
		verify_api_password()
		if params[:guildid].nil? or params[:flag].nil? then throw "ERR: missing params" end
		
		flag = params[:flag].to_i
		guildid = params[:guildid].to_i
		weekid = get_week()
		
		target_guild = Guild.where(:id => guildid).first
		if target_guild.nil? then throw "ERR: guild not found" end
		
		bonus_flag_pre = target_guild.bonus_flag
			
		target_guild.bonus_weekid = weekid
		target_guild.bonus_flag = flag
		
		target_guild.save!
		
		ReportEvtController.write_evt(ReportEvent.PURCHASE_GUILD_BONUS, guildid, flag, "pre(%d) post(%d) week_id(%d)" % [bonus_flag_pre, flag, weekid])
		
		Guild.clear_data_from_cached(guildid)
		render :json => { :Ok => true, :Status => 0, :Message => "", :GuildData => Guild.get_guild_data_from_cached(guildid) }
	end
			
	def change_recruitment_state
		verify_api_password()
		if params[:guildid].nil? or params[:state].nil? then throw "ERR: missing params" end

		state = params[:state].to_i
		guildid = params[:guildid].to_i

		target_guild = Guild.where(:id => guildid).first
		if target_guild.nil? then throw "ERR: guild not found" end

		if state < 0 or state > 2 then throw "ERR: invalid state" end

		target_guild.recruitment_state = state

		target_guild.save!

		Guild.clear_data_from_cached(guildid)
		render :json => { :Ok => true, :Status => 0, :Message => "", :GuildData => Guild.get_guild_data_from_cached(guildid) }
	end
	
	def get_global_contribution_leaderboard
		if params[:weekid].nil? then throw "ERR: missing params" end
		weekid = params[:weekid].to_i
		redis_key = "guild#get_global_contribution_leaderboard weekid(%d)" % [weekid]
		rtv_data = redis_get_obj(redis_key)
		if rtv_data.nil? then
			rtv_data = []
			GuildWeekContributionEntry.where(:week_id => weekid).order(contribution_points_total: :desc).limit(15).each_with_index { |itr_entry, i_rank|
				itr_data = Guild.get_guild_data_from_cached(itr_entry.guild_id)
				itr_data[:CurrentWeekContributionInfo][:Rank] = i_rank
				rtv_data << itr_data
			}
			redis_set_obj(redis_key, rtv_data, 2.minutes)
		end
		render :json => rtv_data
	end
	
	def get_previous_week_contribution_leaderboard
		if params[:weekid].nil? then throw "ERR: missing params" end
		weekid = params[:weekid].to_i
		limit_ct = 15
		if params[:limit].nil? == false then limit_ct = params[:limit].to_i end
		
		rtv_data = []
		GuildWeekContributionEntry.where(:week_id => weekid).order(contribution_points_total: :desc).limit(limit_ct).each_with_index { |itr_entry, i_rank|
			itr_data = Guild.get_guild_data_for_previous_week(itr_entry.guild_id, weekid)
			itr_data[:CurrentWeekContributionInfo][:Rank] = i_rank
			rtv_data << itr_data
		}
		render :json => rtv_data
	end
	
	def self.get_contribution_leaderboard_status_redis_key(weekid,guildid) return "guild#get_contribution_leaderboard_status weekid(%d) guildid(%d)" % [weekid, guildid] end
	def self.clear_cache_contribution_leaderboard_status(guildid)
		redis_key = GuildController.get_contribution_leaderboard_status_redis_key(get_week(),guildid)
		redis_del(redis_key)
	end
	
	def get_contribution_leaderboard_status
		if params[:guildid].nil? or params[:weekid].nil? then throw "ERR: missing params" end
		weekid = params[:weekid].to_i
		guildid = params[:guildid].to_i
		redis_key = GuildController.get_contribution_leaderboard_status_redis_key(weekid,guildid)
		rtv_data = redis_get_obj(redis_key)
		if rtv_data.nil? then
			rtv_data = {}
			if GuildWeekContributionEntry.get_guildid_week_contribution_info_from_cached(guildid, weekid)[:IsEntered] == true then
				tar_guild_data = Guild.get_guild_data_from_cached(guildid)
				tar_rank = tar_guild_data[:CurrentWeekContributionInfo][:Rank]
				rtv_data[:YourTeam] = tar_guild_data
				
				next_rank = tar_rank - 1
				if next_rank >= 0 then
					next_entry = GuildWeekContributionEntry.where(:week_id => weekid).order(contribution_points_total: :desc).limit(1).offset(next_rank).first
					if !next_entry.nil? and next_entry.guild_id == guildid then
						next_rank -= 1
						next_entry = nil
						if next_rank >= 0 then
							next_entry = GuildWeekContributionEntry.where(:week_id => weekid).order(contribution_points_total: :desc).limit(1).offset(next_rank).first
						end
					end
					
					if !next_entry.nil? then
						rtv_data[:NextTeam] = Guild.get_guild_data_from_cached(next_entry.guild_id)
					end
				end
				
				prev_rank = tar_rank + 1
				if prev_rank >= 0 then
					prev_entry = GuildWeekContributionEntry.where(:week_id => weekid).order(contribution_points_total: :desc).limit(1).offset(prev_rank).first
					if !prev_entry.nil? and prev_entry.guild_id == guildid then
						prev_rank += 1
						prev_entry = nil
						if prev_rank >= 0 then
							prev_entry = GuildWeekContributionEntry.where(:week_id => weekid).order(contribution_points_total: :desc).limit(1).offset(prev_rank).first
						end
					end
					
					if !prev_entry.nil? then
						rtv_data[:PrevTeam] = Guild.get_guild_data_from_cached(prev_entry.guild_id)
					end
				end
			end
			redis_set_obj(redis_key, rtv_data, 2.minutes)
		end
		render :json => rtv_data
	end
	
end
