require_dependency 'playerblob_list_type'

class DailyMissionProgress < ApplicationRecord
	extend PlayerblobListType
	
	# :count
	# :completed
	# :day
	belongs_to :player
	belongs_to :daily_mission
	
	# -- Override
	def self.get_unique_key() 
		return :MissionID
	end
	
	# -- Override
	def self.changelist_add_item(item, tar_player, dayid)
		missionid = item[:UniqueKey]
		count = item[:Value][:Count]
		completed = item[:Value][:Completed]
		
		begin
			param_dayid = item[:Value][:DayID]
			if !param_dayid.nil?
				if param_dayid != dayid
					ReportEvtController.write_evt(
						ReportEvent.DAILY_MISSION_CHANGELIST_ADD_DAY_MISMATCH(), 
						tar_player.rbxid, 
						0, 
						{
							:DayID => dayid,
							:ParamDayID => param_dayid,
							:Time => Time.now.to_s
						}.to_json
					)
				end
			end
		rescue
		end
			
		tar_daily_mission = DailyMission.where(:day => dayid, :mission_id => missionid).first
		throw "no DailyMission where day(%d) missionid(%d)" % [dayid, missionid] if tar_daily_mission.nil?
		
		tar_element = DailyMissionProgress.find_or_create_by(:player_id => tar_player.id, :daily_mission_id => tar_daily_mission.id)
		tar_element.count = count
		tar_element.completed = completed
		tar_element.day = dayid
		
		if !tar_element.valid?
			throw tar_element.errors.full_messages
		end
		
		tar_element.save()
	end
	
	# -- Override
	def self.changelist_remove_item(item, tar_player, dayid)
		missionid = item[:UniqueKey]
		
		tar_daily_mission = DailyMission.where(:day => dayid, :mission_id => missionid).first
		throw "no DailyMission where day(%d) missionid(%d)" % [dayid, missionid] if tar_daily_mission.nil?
		
		tar_elements = DailyMissionProgress.where(:player_id => tar_player.id, :daily_mission_id => tar_daily_mission.id)
		tar_elements.destroy_all()
	end
	
	# -- Override
	def self.changelist_modify_item(item, tar_player, dayid)
		missionid = item[:UniqueKey]
		property = item[:Property]
		value = item[:Value]
		
		tar_daily_mission = DailyMission.where(:day => dayid, :mission_id => missionid).first
		throw "no DailyMission where day(%d) missionid(%d)" % [dayid, missionid] if tar_daily_mission.nil?
		
		tar_element = DailyMissionProgress.where(:player_id => tar_player.id, :daily_mission_id => tar_daily_mission.id).first
		
		if property == :Count
			tar_element.count = value
			
		elsif property == :Completed
			tar_element.completed = value
		
		elsif property == :DayID
			begin
				ReportEvtController.write_evt(
					ReportEvent.DAILY_MISSION_CHANGELIST_MODIFY_DAY_MISMATCH(), 
					tar_player.rbxid, 
					0, 
					{
						:DayID => dayid,
						:ParamDayID => value,
						:Time => Time.now.to_s
					}.to_json
				)
			rescue
			end
			
		else
			throw property
		end
		
		tar_element.save()
	end
	
	# -- Override
	def self.validate_list_element(itr)
		throw :MissionID if !itr[:MissionID].is_a?(Integer)
		throw :Count if !itr[:Count].is_a?(Integer)
		throw :Completed if !itr[:Completed].is_a?(Boolean)
		throw :DayID if !itr[:DayID].is_a?(Integer)
	end
	
	# -- Override
	def self.create_playerblob_from_database(playerblob, tar_player, rbxid, dayid)
		DailyMissionProgress.where(:day => dayid, :player_id => tar_player.id).each {|progress|
			playerblob.DayMissionProgress.push({
				:MissionID => progress.daily_mission.mission_id,
				:Count => progress.count,
				:Completed => progress.completed,
				:DayID => dayid
			})
		}
	end
	
	# -- Override
	def self.validate_properties_from_json(properties_list)
		properties_list.each { |itr_daily_mission_progress|
			if itr_daily_mission_progress[:DayID].nil?
				itr_daily_mission_progress[:DayID] = get_day_id()
			end
		}
	end
	
	# -- Override
	def self.validate_playerblob_changelist(stored_playerblob, param_playerblob, changelist, dayid)
		begin
			param.DayMissionProgress.each { |itr_day_mission_progress|
				if !itr_day_mission_progress[:DayID].nil? && itr_day_mission_progress[:DayID] != dayid
					ReportEvtController.write_evt(
						ReportEvent.DAILY_MISSION_PRECHANGELIST_MISMATCH_DAY(), 
						stored_playerblob.UserId, 
						0, 
						{
							:DayID => dayid,
							:ParamDayID => itr_day_mission_progress[:DayID],
							:Time => Time.now.to_s
						}.to_json
					)
					break
				end
			}
		rescue
		end
	end
	
end
