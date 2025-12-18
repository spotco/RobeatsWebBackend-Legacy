require_dependency 'util'
require_dependency 'data_update'

class DanceController < ApplicationController
	def info_update
		verify_api_password()
		
		did_update, update_time = is_updated_data(controller_name(),params[:dance].to_json)
		if did_update
			params[:dance].each { |itr|
				dance_id = itr["dance_id"].to_i
				name = itr["name"].to_s
				default = itr["default"].to_b
				rarity = itr["rarity"].to_i
				
				tar_dancedb = DanceDatabase.where(:dance_id => dance_id).first
				if tar_dancedb.nil?
					tar_dancedb = DanceDatabase.new()
				end
				
				tar_dancedb.dance_id = dance_id
				tar_dancedb.name = name
				tar_dancedb.default = default
				tar_dancedb.rarity = rarity
				
				tar_dancedb.save()
			}
			DanceDatabase.clear_cache()
		end
		
		render :json => {
			:DidUpdate => did_update,
			:UpdateTime => update_time
		}
	end
end