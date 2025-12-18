require_dependency 'util'
require_dependency 'playerblob_list_type'

class WeeklyMissionProgress < ApplicationRecord
	extend PlayerblobListType
	
	# :count
	# :completed
	# :week_id
	belongs_to :player
	belongs_to :weekly_mission
	
	# -- Override
	def self.get_unique_key() 
		return :MissionID
	end
	
	# -- Override
	def self.changelist_add_item(item, tar_player, dayid)
		missionid = item[:UniqueKey]
		count = item[:Value][:Count]
		completed = item[:Value][:Completed]
		
		week_id = get_week_for_dayid(dayid)
		tar_weekly_mission = WeeklyMission.where(:week_id => week_id, :mission_id => missionid).first
		throw "no WeeklyMission where week(%d) missionid(%d)" % [week_id, missionid] if tar_weekly_mission.nil?
		
		tar_element = WeeklyMissionProgress.find_or_create_by(:player_id => tar_player.id, :weekly_mission_id => tar_weekly_mission.id)
		tar_element.count = count
		tar_element.completed = completed
		tar_element.week_id = week_id
		
		if !tar_element.valid?
			throw tar_element.errors.full_messages
		end
		
		tar_element.save()
	end
	
	# -- Override
	def self.changelist_remove_item(item, tar_player, dayid)
		missionid = item[:UniqueKey]
		
		week_id = get_week_for_dayid(dayid)
		tar_weekly_mission = WeeklyMission.where(:week_id => week_id, :mission_id => missionid).first
		throw "no WeeklyMission where week(%d) missionid(%d)" % [week_id, missionid] if tar_weekly_mission.nil?
		
		tar_elements = WeeklyMissionProgress.where(:player_id => tar_player.id, :weekly_mission_id => tar_weekly_mission.id)
		tar_elements.destroy_all()
	end
	
	# -- Override
	def self.changelist_modify_item(item, tar_player, dayid)
		missionid = item[:UniqueKey]
		property = item[:Property]
		value = item[:Value]
		
		week_id = get_week_for_dayid(dayid)
		tar_weekly_mission = WeeklyMission.where(:week_id => week_id, :mission_id => missionid).first
		throw "no WeeklyMission where week(%d) missionid(%d)" % [week_id, missionid] if tar_weekly_mission.nil?
		
		tar_element = WeeklyMissionProgress.where(:player_id => tar_player.id, :weekly_mission_id => tar_weekly_mission.id).first
		
		if property == :Count
			tar_element.count = value
		
		elsif property == :Completed
			tar_element.completed = value
			
		elsif property == :WeekID
			ReportEvtController.write_evt(
				ReportEvent.WEEKLY_MISSION_CHANGELIST_MODIFY_WEEK_MISMATCH(), 
				tar_player.rbxid, 
				0, 
				{
					:WeekID => week_id,
					:ParamWeekID => value,
					:Time => Time.now.to_s
				}.to_json
			)
		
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
		throw :WeekID if !itr[:WeekID].is_a?(Integer)
	end
	
	# -- Override
	def self.create_playerblob_from_database(playerblob, tar_player, rbxid, dayid)
		week_id = get_week_for_dayid(dayid)
		WeeklyMissionProgress.where(:week_id => week_id, :player_id => tar_player.id).each {|progress|
			playerblob.WeekMissionProgress.push({
				:MissionID => progress.weekly_mission.mission_id,
				:Count => progress.count,
				:Completed => progress.completed,
				:WeekID => week_id
			})
		}
	end
	
	# -- Override
	def self.validate_properties_from_json(properties_list)
		properties_list.each { |itr_weekly_mission_progress|
			if itr_weekly_mission_progress[:WeekID].nil?
				itr_weekly_mission_progress[:WeekID] = get_week()
			end
		}
	end
	
end
