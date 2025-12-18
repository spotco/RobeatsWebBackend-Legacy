require_dependency 'data_update'
require_dependency 'util'

class EquipmentController < ApplicationController
	
	def update
		verify_api_password()
		
		did_update, update_time = is_updated_data(controller_name(),params[:update].to_json)
		if did_update
			params[:update].each { |itr|
				equipmentid = itr["equipmentid"]
				name = itr["name"]
				slot = itr["slot"]
				gearpower = itr["gearpower"]
				tier = itr["tier"]
				craftable = itr["craftable"]
				
				if name.nil? || slot.nil? || gearpower.nil? || tier.nil?
					throw "update must have equipmentid, name, slot, gearpower, tier"
				end
				
				tar_equipdb = EquipmentDatabase.get_create_equipmentdatabase(equipmentid)
				tar_equipdb.name = name
				tar_equipdb.slot = slot
				tar_equipdb.gearpower = gearpower
				tar_equipdb.tier = tier
				tar_equipdb.craftable = craftable
				tar_equipdb.save()
			}
			EquipmentDatabase.clear_cache()
		end
		
		render :json => {
			:DidUpdate => did_update,
			:UpdateTime => update_time
		}
	end

end
