require_dependency 'data_update'

class CraftingController < ApplicationController

	def info_update
		verify_api_password()
		
		any_did_update = false
		
		did_update, update_time = is_updated_data(controller_name() + "Material",params[:update].to_json)
		if did_update
			params[:update].each { |itr|
				material_id = itr["material_id"].to_i
				name = itr["name"]
				tier = itr["tier"].to_i
				material_type = itr["material_type"].to_i

				tar_materialdb = MaterialDatabase.where(:material_id => material_id).first
				if tar_materialdb.nil?
					tar_materialdb = MaterialDatabase.new()
				end
				tar_materialdb.material_id = material_id
				tar_materialdb.name = name
				tar_materialdb.tier = tier
				tar_materialdb.material_type = material_type
				tar_materialdb.save()
			}
			MaterialDatabase.clear_cache()
		end
		any_did_update ||= did_update
		
		did_update, update_time = is_updated_data(controller_name() + "Upgrade",params[:upgrade_update].to_json)
		if did_update
			params[:upgrade_update].each { |itr|
				upgrade_id = itr["upgrade_id"].to_i
				name = itr["name"]
				
				tar_upgradedb = UpgradeDatabase.where(:upgrade_id => upgrade_id).first
				if tar_upgradedb.nil?
					tar_upgradedb = UpgradeDatabase.new()
				end
				tar_upgradedb.upgrade_id = upgrade_id
				tar_upgradedb.name = name
				tar_upgradedb.save()
			}
			UpgradeDatabase.clear_cache()
		end
		any_did_update ||= did_update
		
		did_update, update_time = is_updated_data(controller_name() + "PetInfo", params[:pet_info].to_json)
		if did_update
			params[:pet_info].each { |itr|
				pet_id = itr["pet_id"].to_i
				name = itr["name"].to_s
				material_id = itr["materialid"].to_i
				rarity = itr["rarity"].to_i
				
				tar_materialdb = MaterialDatabase.where(:material_id => material_id).first
				
				tar_petdb = PetDatabase.where(:pet_id => pet_id).first
				if tar_petdb.nil?
					tar_petdb = PetDatabase.new()
				end
				tar_petdb.pet_id = pet_id
				tar_petdb.name = name
				tar_petdb.material_database_id = tar_materialdb.id
				tar_petdb.rarity = rarity
				tar_petdb.save()
			}
			PetDatabase.clear_cache()
		end
		any_did_update ||= did_update

		render :json => {
			:DidUpdate => any_did_update,
			:UpdateTime => update_time
		}
	end

end
