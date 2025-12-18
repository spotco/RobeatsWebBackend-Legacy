require_dependency 'playerblob_list_type'

class PlayerLoadout < ApplicationRecord
	extend PlayerblobListType
	
	#add_column :player_loadouts, :loadout_id, :integer, default: 0
	#add_column :player_loadouts, :loadout_index, :integer, default: 1
	#add_column :player_loadouts, :visible, :boolean, default: true
	#add_reference :player_loadouts, :player_owned_pets, foreign_key: true
	#add_column :player_loadouts, :pet_slot, :integer
	belongs_to :player
	belongs_to :player_equipment_inventory_element, optional: true
	belongs_to :player_owned_pet, optional: true
	
	# -- Override
	def self.get_unique_key() 
		return :ID
	end
	
	# -- Override
	def self.changelist_add_item(item, tar_player, dayid)
		loadout_id = item[:UniqueKey]
		ownedid = item[:Value][:OwnedID]
		loadout_index = item[:Value][:LoadoutIndex]
		visible = item[:Value][:Visible]
		pet_ownedid = item[:Value][:PetOwnedID]
		pet_slot = item[:Value][:PetSlot]
		
		tar_loadout_element = PlayerLoadout.find_or_create_by(:player_id => tar_player.id, :loadout_id => loadout_id)
		
		if ownedid != -1 then
			inventory_element = PlayerEquipmentInventoryElement.where(:player_id => tar_player.id, :ownedid => ownedid).first
			throw "PlayerLoadout cannot find playerid(%d) ownedid(%d)" % [tar_player.rbxid, ownedid] if inventory_element.nil?
			tar_loadout_element.player_equipment_inventory_element_id = inventory_element.id
		
		elsif pet_ownedid != -1 then
			owned_pet = PlayerOwnedPet.where(:player_id => tar_player.id, :ownedid => pet_ownedid).first
			throw "PlayerLoadout cannot find playerid(%d) pet_ownedid(%d)" % [tar_player.rbxid, pet_ownedid] if owned_pet.nil?
			tar_loadout_element.player_owned_pet_id = owned_pet.id
			
		end
		tar_loadout_element.loadout_index = loadout_index
		tar_loadout_element.visible = visible
		tar_loadout_element.pet_slot = pet_slot
		
		if !tar_loadout_element.valid?
			throw tar_loadout_element.errors.full_messages
		end
		
		tar_loadout_element.save()
	end
	
	# -- Override
	def self.changelist_remove_item(item, tar_player, dayid)
		loadout_id = item[:UniqueKey]
		
		tar_elements = PlayerLoadout.where(:player_id => tar_player.id, :loadout_id => loadout_id)
		tar_elements.destroy_all
	end
	
	# -- Override
	def self.changelist_modify_item(item, tar_player, dayid)
		property = item[:Property]
		loadout_id = item[:UniqueKey]
		
		tar_loadout_element = PlayerLoadout.find_or_create_by(:player_id => tar_player.id, :loadout_id => loadout_id)
		
		if property == :LoadoutIndex
			loadout_index = item[:Value]
			tar_loadout_element.loadout_index = loadout_index
			
		elsif property == :OwnedID
			ownedid = item[:Value]
			if ownedid != -1 then
				inventory_element = PlayerEquipmentInventoryElement.where(:player_id => tar_player.id, :ownedid => ownedid).first
				throw "PlayerLoadout cannot find playerid(%d) ownedid(%d)" % [tar_player.rbxid, ownedid] if inventory_element.nil?
				tar_loadout_element.player_equipment_inventory_element_id = inventory_element.id
			else
				tar_loadout_element.player_equipment_inventory_element = nil
			end
			
		elsif property == :PetOwnedID
			pet_ownedid = item[:Value]
			if pet_ownedid != -1 then
				owned_pet = PlayerOwnedPet.where(:player_id => tar_player.id, :ownedid => pet_ownedid).first
				throw "PlayerLoadout cannot find playerid(%d) pet_ownedid(%d)" % [tar_player.rbxid, pet_ownedid] if owned_pet.nil?
				tar_loadout_element.player_owned_pet_id = owned_pet.id
			else
				tar_loadout_element.player_owned_pet = nil
			end
			
		elsif property == :PetSlot
			tar_loadout_element.pet_slot = item[:Value]
			
		elsif property == :Visible
			visible = item[:Value]
			tar_loadout_element.visible = visible
			
		else
			throw property
		end
		
		if !tar_loadout_element.valid?
			throw tar_loadout_element.errors.full_messages
		end
		
		tar_loadout_element.save()
	end
	
	# -- Override
	def self.validate_list_element(itr)
		throw :OwnedID if !itr[:OwnedID].is_a?(Integer)
		throw :LoadoutIndex if !itr[:LoadoutIndex].is_a?(Integer)
		throw :Visible if !itr[:Visible].is_a?(Boolean)
		throw :PetOwnedID if !itr[:PetOwnedID].is_a?(Integer)
		throw :PetSlot if !itr[:PetSlot].is_a?(Integer)
	end
	
	# -- Override
	def self.create_playerblob_from_database(playerblob, tar_player, rbxid, dayid)
		tar_player.player_loadouts.each { |element|
			playerblob.Loadouts.push({
				:ID => element.loadout_id,
				:OwnedID => !element.player_equipment_inventory_element.nil? ? element.player_equipment_inventory_element.ownedid : -1,
				:LoadoutIndex => element.loadout_index,
				:Visible => element.visible,
				:PetOwnedID => !element.player_owned_pet.nil? ? element.player_owned_pet.ownedid : -1,
				:PetSlot => !element.player_owned_pet.nil? ? element.pet_slot : -1
			})
		}
	end
	
	# -- Override
	def self.get_partial_for_rbxid(rbxid)
		return redis_get_obj(self.cache_partial_key_for_rbxid(rbxid))
	end
	
	# -- Override
	def self.write_partial_for_playerblob_rbxid(playerblob, rbxid)
		redis_set_obj(self.cache_partial_key_for_rbxid(rbxid), playerblob.Loadouts, $PARTIAL_EXPIRE_TIME)
	end
	
	# -- Override
	def self.validate_properties_from_json(properties_list)
		properties_list.each { |itr_loadout|
			if itr_loadout[:PetOwnedID].nil?
				itr_loadout[:PetOwnedID] = -1
			end
			if itr_loadout[:PetSlot].nil?
				itr_loadout[:PetSlot] = -1
			end	
		}
	end
end