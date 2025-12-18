require_dependency 'data_update'

class TitleController < ApplicationController
	def info_update
		verify_api_password()
		
		did_update, update_time = is_updated_data(controller_name(),params[:title].to_json)
		if did_update
			params[:title].each { |itr|
				title_id = itr[:title_id].to_i
				name = itr[:name].to_s
				
				tar_titledb = TitleDatabase.where(:title_id => title_id).first
				if tar_titledb.nil?
					tar_titledb = TitleDatabase.new()
				end
				
				tar_titledb.title_id = title_id
				tar_titledb.name = name
				tar_titledb.save()
			}
			
			TitleDatabase.clear_cache()
		end
		
		render :json => {
			:DidUpdate => did_update,
			:UpdateTime => update_time
		}
	end
end