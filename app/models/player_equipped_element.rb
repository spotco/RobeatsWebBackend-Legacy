require_dependency 'playerblob_list_type'

class PlayerEquippedElement < ApplicationRecord
	extend PlayerblobListType
	
  #visible (boolean)
  
  belongs_to :player
  belongs_to :player_equipment_inventory_element
	
	# -- Override
	def self.get_unique_key() 
		return :OwnedID
	end
	
	# -- Override
	def self.changelist_add_item(item, tar_player, dayid)
		ownedid = item[:UniqueKey]
		visible = item[:Value][:Visible]
		
		inventory_element = PlayerEquipmentInventoryElement.where(:player_id => tar_player.id, :ownedid => ownedid).first
		throw "cannot find playerid(%d) ownedid(%d)" % [tar_player.rbxid, ownedid] if inventory_element.nil?
		
		tar_element = PlayerEquippedElement.find_or_create_by(:player_id => tar_player.id, :player_equipment_inventory_element_id => inventory_element.id)
		tar_element.visible = visible
		
		if !tar_element.valid?
			throw tar_element.errors.full_messages
		end
		
		tar_element.save()
	end
	
	# -- Override
	def self.changelist_remove_item(item, tar_player, dayid)
		ownedid = item[:UniqueKey]
		
		inventory_element = PlayerEquipmentInventoryElement.where(:player_id => tar_player.id, :ownedid => ownedid).first
		throw "cannot find playerid(%d) ownedid(%d)" % [tar_player.rbxid, ownedid] if inventory_element.nil?
		
		tar_elements = PlayerEquippedElement.where(:player_id => tar_player.id, :player_equipment_inventory_element_id => inventory_element.id)
		tar_elements.destroy_all
	end
	
	# -- Override
	def self.changelist_modify_item(item, tar_player, dayid)
		ownedid = item[:UniqueKey]
		property = item[:Property]
		value = item[:Value]
		
		inventory_element = PlayerEquipmentInventoryElement.where(:player_id => tar_player.id, :ownedid => ownedid).first
		throw "cannot find playerid(%d) ownedid(%d)" % [tar_player.rbxid, ownedid] if inventory_element.nil?
		
		tar_element = PlayerEquippedElement.where(:player_id => tar_player.id, :player_equipment_inventory_element_id => inventory_element.id).first
		
		if property == :Visible
			tar_element.visible = value
		else
			throw property
		end
		
		tar_element.save()
	end
	
	# -- Override
	def self.validate_list_element(itr)
		throw :OwnedID if !itr[:OwnedID].is_a?(Integer)
		throw :Visible if !itr[:Visible].is_a?(Boolean)
	end
	
	# -- Override
	def self.create_playerblob_from_database(playerblob, tar_player, rbxid, dayid)
		tar_player.player_equipped_elements.each { |element|
			playerblob.Equipped.push({
				:OwnedID => element.player_equipment_inventory_element.ownedid,
				:Visible => element.visible
			})
		}
	end
	
	# -- Override
	def self.get_partial_for_rbxid(rbxid)
		return redis_get_obj(self.cache_partial_key_for_rbxid(rbxid))
	end
	
	# -- Override
	def self.write_partial_for_playerblob_rbxid(playerblob, rbxid)
		redis_set_obj(self.cache_partial_key_for_rbxid(rbxid), playerblob.Equipped, $PARTIAL_EXPIRE_TIME)
	end
end
