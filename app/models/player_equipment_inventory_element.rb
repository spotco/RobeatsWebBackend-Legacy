require_dependency 'playerblob_list_type'

class PlayerEquipmentInventoryElement < ApplicationRecord
	extend PlayerblobListType

  # :ownedid (integer)
	#t.integer :boost_used_count
	#t.integer :boost_used_id

  belongs_to :equipment_database
  belongs_to :player

  has_many :player_equipped_elements, dependent: :destroy
	has_many :player_equipment_inventory_element_upgrades, dependent: :destroy
	has_many :player_loadouts, dependent: :destroy

	# -- Override
	def self.get_unique_key()
		return :OwnedID
	end

	# -- Override
	def self.changelist_add_item(item, tar_player, dayid)
		ownedid = item[:UniqueKey]
		equipmentid = item[:Value][:EquipmentID]

		tar_element = PlayerEquipmentInventoryElement.find_or_create_by(
			:player_id => tar_player.id,
			:ownedid => ownedid
		)
		tar_element.equipment_database_id = EquipmentDatabase.equipmentdatabase_id_for_equipmentid(equipmentid)
		
		param_boost_used_count = item[:Value][:BoostUsedCount]
		if !param_boost_used_count.nil?
			tar_element.boost_used_count = param_boost_used_count
		else
			tar_element.boost_used_count = 0
		end
		param_boost_used_id = item[:Value][:BoostUsedID]
		if !param_boost_used_id.nil?
			tar_element.boost_used_id = param_boost_used_id
		else
			tar_element.boost_used_id = 0
		end
		
		param_override_appearance_id = item[:Value][:OAID]
		if !param_override_appearance_id.nil?
			tar_element.override_appearance_id = param_override_appearance_id
		else
			tar_element.override_appearance_id = 0
		end
		
		if !tar_element.valid?
			throw tar_element.errors.full_messages
		end

		tar_element.save()
	end

	# -- Override
	def self.changelist_remove_item(item, tar_player, dayid)
		ownedid = item[:UniqueKey]

		tar_elements = PlayerEquipmentInventoryElement.where(:player_id => tar_player.id, :ownedid => ownedid)
		tar_elements.destroy_all()
	end

	# -- Override
	def self.changelist_modify_item(item, tar_player, dayid)
		ownedid = item[:UniqueKey]
		property = item[:Property]
		value = item[:Value]
		old_value = item[:OldValue]
		
		if property == :Upgrades
			throw :OldValue if old_value.nil?
			PlayerEquipmentInventoryElementUpgrade.changelist_modify_sublist_upgrade_item(
				tar_player.id,
				ownedid,
				value,
				old_value
			)
			return
		end

		tar_element = PlayerEquipmentInventoryElement.where(:player_id => tar_player.id, :ownedid => ownedid).first
		throw "no PlayerEquipmentInventoryElement for rbxid(%d) ownedid(%d)" % [tar_player.rbxid, ownedid] if tar_element.nil?

		if property == :EquipmentID
			tar_element.equipment_database_id = EquipmentDatabase.equipmentdatabase_id_for_equipmentid(value)
		elsif property == :BoostUsedCount
			tar_element.boost_used_count = value
		elsif property == :BoostUsedID
			tar_element.boost_used_id = value
		elsif property == :OAID
			tar_element.override_appearance_id = value
		else
			throw property
		end

		tar_element.save()
	end

	# -- Override
	def self.validate_list_element(itr)
		throw :EquipmentID if !itr[:EquipmentID].is_a?(Integer)
		throw :OwnedID if !itr[:OwnedID].is_a?(Integer)
		throw :BoostUsedCount if !itr[:BoostUsedCount].is_a?(Integer)
		throw :BoostUsedID if !itr[:BoostUsedID].is_a?(Integer)
		throw :OAID if !itr[:OAID].is_a?(Integer)
		throw ":Upgrades (%s)" % [JSON.dump(itr)]  if !itr[:Upgrades].is_a?(Array)
		itr[:Upgrades].each { |itr_upgrade|
			throw :Ugrades_UpgradeID if !itr_upgrade[:UpgradeID].is_a?(Integer)
			throw :Upgrades_Index if !itr_upgrade[:Index].is_a?(Integer)
		}
	end

	# -- Override
	def self.create_playerblob_from_database(playerblob, tar_player, rbxid, dayid)
		tar_player.player_equipment_inventory_elements.each { |element|
			playerblob.OwnedEquipment.push({
				:EquipmentID => element.equipment_database.equipmentid,
				:OwnedID => element.ownedid,
				:BoostUsedCount => element.boost_used_count.nil? ? 0 : element.boost_used_count,
				:BoostUsedID => element.boost_used_id.nil? ? 0 : element.boost_used_id,
				:OAID => element.override_appearance_id.nil? ? 0 : element.override_appearance_id,
				:Upgrades => PlayerEquipmentInventoryElementUpgrade.get_upgrade_json_for_equipment_inventory_element(element)
			})
		}
	end

	# -- Override
	def self.get_partial_for_rbxid(rbxid)
		return redis_get_obj(self.cache_partial_key_for_rbxid(rbxid))
	end
	
	# -- Override
	def self.write_partial_for_playerblob_rbxid(playerblob, rbxid)
		redis_set_obj(self.cache_partial_key_for_rbxid(rbxid), playerblob.OwnedEquipment, $PARTIAL_EXPIRE_TIME)
	end
	
	# -- Override
	def self.validate_properties_from_json(properties_list)
		properties_list.each { |itr_inventory_element|
			if itr_inventory_element[:BoostUsedCount].nil?
				itr_inventory_element[:BoostUsedCount] = 0
			end
			if itr_inventory_element[:BoostUsedID].nil?
				itr_inventory_element[:BoostUsedID] = 0
			end
			if itr_inventory_element[:OAID].nil?
				itr_inventory_element[:OAID] = 0
			end
		}
	end
end
