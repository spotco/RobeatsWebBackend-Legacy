class ChallengePassController < ApplicationController
	
	def write
		verify_password(params[:pw])
		
		json_blob = JSON.parse(params[:json].to_s)
		json_blob.each { |itr_month|
			month_id = itr_month["Month"].to_i
			itr_month["ChallengePassItems"].each { |itr_item|
				index = itr_item["Index"].to_i
				point_count = itr_item["PointCount"].to_i
				reward_type = itr_item["RewardType"].to_i
				reward_count = itr_item["RewardCount"].to_i
				reward_id = itr_item["RewardID"].to_i
				vip_required = itr_item["VIPRequired"].to_b
				
				tar_challengepass_item = ChallengePassItem.where(:month_id => month_id).where(:index => index).first
				if tar_challengepass_item == nil
					tar_challengepass_item = ChallengePassItem.new()
					tar_challengepass_item.month_id = month_id
					tar_challengepass_item.index = index
				end
				
				tar_challengepass_item.point_count = point_count
				tar_challengepass_item.reward_type = reward_type
				tar_challengepass_item.reward_count = reward_count
				tar_challengepass_item.reward_id = reward_id
				tar_challengepass_item.vip_required = vip_required
				
				if tar_challengepass_item.valid? == false
					throw tar_challengepass_item.errors.full_messages
				end
				
				tar_challengepass_item.save()
			}
		}
		notify_data_updated()
		render :plain => "ok"
	end
	
	def get
		tar_day_id = params[:dayid]
		if tar_day_id == nil then
			tar_day_id = get_day_id()
		else
			tar_day_id = tar_day_id.to_i
		end
		
		tar_month_id = get_month_for_dayid(tar_day_id)
		
		rtv = []
		ChallengePassItem.where(:month_id => tar_month_id).order(:index).each { |itr|
			rtv << {
				:Index => itr.index,
				:PointCount => itr.point_count,
				:RewardType => itr.reward_type,
				:RewardCount => itr.reward_count,
				:RewardID => itr.reward_id,
				:VIPRequired => itr.vip_required
			}
		}
		
		render :json => rtv
	end
	
end