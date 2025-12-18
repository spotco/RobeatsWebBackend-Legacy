require_dependency 'playerblob_list_type'

class PlayerEquipmentInventoryElementUpgrade < ApplicationRecord
	extend PlayerblobSubListType

  # :index (integer)

  belongs_to :upgrade_database
  belongs_to :player_equipment_inventory_element
	
	# -- Override
	def self.changelist_handle_submodel_type(tar_value,old_value)
		# [{:Index:0,:UpgradeID:4},{:Index:1,:UpgradeID:19}]
		
		added, removed, modified = PlayerEquipmentInventoryElementUpgrade.get_json_diffs(tar_value,old_value)
		if (added.length > 0) or (removed.length > 0) or (modified.length > 0)
			# [{ :Index => index, :UpgradeID => upgradeid }]
			return true, tar_value
		end
		
		return false, nil #has_change, changed_value
	end
	
	def self.changelist_modify_sublist_upgrade_item(playerid,ownedid,tar_value,old_value)
		tar_equipment_element = PlayerEquipmentInventoryElement.where(:player_id => playerid, :ownedid => ownedid).first
		throw "no PlayerEquipmentInventoryElement for rbxid(%d) ownedid(%d)" % [playerid, ownedid] if tar_equipment_element.nil?
		
		added,removed,modified = PlayerEquipmentInventoryElementUpgrade.get_json_diffs(tar_value,old_value)
		# puts "---changelist_modify_sublist_upgrade_item player(%d) ownedid(%d)---tar_value(%s)\nold_value(%s)\nadded(%s)\nremoved(%s)\nmodified(%s)" % 
		# 	[
		# 		playerid,
		# 		ownedid,
		# 		tar_value,
		# 		old_value,
		# 		added,
		# 		removed,
		# 		modified
		# 	]
		
		added.each { |itr|
			neu_upgrade = PlayerEquipmentInventoryElementUpgrade.new()
			neu_upgrade.index = itr[:Index]
			neu_upgrade.upgrade_database_id = UpgradeDatabase.upgrade_id_to_dbid(itr[:UpgradeID])
			neu_upgrade.player_equipment_inventory_element_id = tar_equipment_element.id
			
			throw ("PlayerEquipmentInventoryElementUpgrade.changelist_modify_sublist_upgrade_item neu_upgrade invalid:" + neu_upgrade.errors.full_messages) if !neu_upgrade.valid?
			
			neu_upgrade.save()
		}
		removed.each { |itr|
			#itr[:Index]
			#itr[:UpgradeID]
			#throw "PlayerEquipmentInventoryElementUpgrade.changelist_modify_sublist_upgrade_item removed"
			
			tar_upgrade = PlayerEquipmentInventoryElementUpgrade.where(
				:player_equipment_inventory_element_id => tar_equipment_element.id, 
				:index => itr[:Index]
			).first
			throw ("PlayerEquipmentInventoryElementUpgrade.changelist_modify_sublist_upgrade_item removed cannot find index:" + itr[:Index].to_s) if tar_upgrade.nil?
			tar_upgrade.destroy()
		}
		modified.each { |itr|
			#throw "PlayerEquipmentInventoryElementUpgrade.changelist_modify_sublist_upgrade_item modified"
			
			tar_upgrade = PlayerEquipmentInventoryElementUpgrade.where(
				:player_equipment_inventory_element_id => tar_equipment_element.id, 
				:index => itr[:Index]
			).first()
			throw ("PlayerEquipmentInventoryElementUpgrade.changelist_modify_sublist_upgrade_item modified cannot find index:" + itr[:Index].to_s) if tar_upgrade.nil?
			tar_upgrade.upgrade_database_id = UpgradeDatabase.upgrade_id_to_dbid(itr[:UpgradeID])
			
			throw ("PlayerEquipmentInventoryElementUpgrade.changelist_modify_sublist_upgrade_item modified invalid:" + tar_upgrade.errors.full_messages) if !tar_upgrade.valid?
			
			tar_upgrade.save()
		}
	end
	
	def self.get_upgrade_json_for_equipment_inventory_element(equipment_inventory_element)
		rtv = []
		equipment_inventory_element.player_equipment_inventory_element_upgrades.order(index: :asc).each { |itr|
			rtv << {
				:UpgradeID => UpgradeDatabase.dbid_to_upgrade_id(itr.upgrade_database_id),
				:Index => itr.index
			}
		}
		return rtv
	end
	
	def self.get_json_diffs(tar_value,old_value)
		# [{"Index":0,"UpgradeID":4},{"Index":1,"UpgradeID":19}]
		throw "tar_value" if !tar_value.is_a?(Array)
		throw "old_value" if !old_value.is_a?(Array)
		
		tar_value_index_to_upgradeid = {}
		tar_value.each { |itr|
			index = itr[:Index]
			upgradeid = itr[:UpgradeID]
			if !index.is_a?(Integer) || !upgradeid.is_a?(Integer) 
				throw "PlayerEquipmentInventoryElementUpgrade:get_json_diffs tar_value(%s) index(%d) upgradeid(%d)" % [JSON.dump(tar_value),index,upgradeid] 
			end
			tar_value_index_to_upgradeid[index] = upgradeid
		}
		
		old_value_index_to_upgradeid = {}
		old_value.each { |itr|
			index = itr[:Index]
			upgradeid = itr[:UpgradeID]
			if !index.is_a?(Integer) || !upgradeid.is_a?(Integer) 
				throw "PlayerEquipmentInventoryElementUpgrade:get_json_diffs tar_value(%s) index(%d) upgradeid(%d)" % [JSON.dump(old_value),index,upgradeid]
			end
			old_value_index_to_upgradeid[index] = upgradeid
		}
		
		added = []
		removed = []
		modified = []
		
		old_value_index_to_upgradeid.each { |index, upgradeid| 
			if tar_value_index_to_upgradeid[index].nil?
				removed << { :Index => index, :UpgradeID => upgradeid }
			elsif tar_value_index_to_upgradeid[index] != old_value_index_to_upgradeid[index]
				#bug here was that it was using upgradeid (aka old_value_index_to_upgradeid[index])
				#make sure we write the updated(tar) value
				modified << { :Index => index, :UpgradeID => tar_value_index_to_upgradeid[index] }
			end
		}
		
		tar_value_index_to_upgradeid.each { |index, upgradeid| 
			if old_value_index_to_upgradeid[index].nil?
				added << { :Index => index, :UpgradeID => upgradeid }
			end
		}
		
		return added, removed, modified
	end
end