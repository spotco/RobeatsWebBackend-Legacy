require_dependency 'playerblob_list_type'

class PlayerEquippedPet < ApplicationRecord
	extend PlayerblobListType
	
	# add_reference :player_equipped_pets, :player, foreign_key: true
	# add_reference :player_equipped_pets, :player_owned_pet, foreign_key: true
	# add_column :player_equipped_pets, :slot, :integer, :default => 0
	# 
	# add_index :player_equipped_pets, [:player_id,:slot], unique: true
	# add_index :player_equipped_pets, [:player_id,:player_owned_pet_id], unique: true
	
	belongs_to :player
	belongs_to :player_owned_pet
	
	# -- Override
	def self.get_unique_key() 
		return :OwnedID
	end
	
	# -- Override
	def self.changelist_add_item(item, tar_player, dayid)
		ownedid = item[:UniqueKey]
		slot = item[:Value][:Slot]
		
		player_owned_pet = PlayerOwnedPet.where(:player_id => tar_player.id, :ownedid => ownedid).first
		throw "cannot find playerid(%d) ownedid(%d)" % [tar_player.rbxid, ownedid] if player_owned_pet.nil?
		
		#since there is "index [:player_id,:player_owned_pet_id], unique: true", make sure nothing of same slot on player
		prev_slot_items = PlayerEquippedPet.where(:player_id => tar_player.id, :slot => slot)
		prev_slot_items.destroy_all
		
		tar_element = PlayerEquippedPet.find_or_create_by(:player_id => tar_player.id, :player_owned_pet_id => player_owned_pet.id)
		tar_element.slot = slot
		
		if !tar_element.valid?
			throw tar_element.errors.full_messages
		end
		
		tar_element.save()
	end
	
	# -- Override
	def self.changelist_remove_item(item, tar_player, dayid)
		ownedid = item[:UniqueKey]
		
		player_owned_pet = PlayerOwnedPet.where(:player_id => tar_player.id, :ownedid => ownedid).first
		throw "cannot find playerid(%d) ownedid(%d)" % [tar_player.rbxid, ownedid] if player_owned_pet.nil?
		
		tar_elements = PlayerEquippedPet.where(:player_id => tar_player.id, :player_owned_pet_id => player_owned_pet.id)
		tar_elements.destroy_all
	end
	
	# -- Override
	def self.changelist_modify_item(item, tar_player, dayid)
		ownedid = item[:UniqueKey]
		property = item[:Property]
		value = item[:Value]
		
		player_owned_pet = PlayerOwnedPet.where(:player_id => tar_player.id, :ownedid => ownedid).first
		throw "cannot find playerid(%d) ownedid(%d)" % [tar_player.rbxid, ownedid] if player_owned_pet.nil?
		
		tar_element = PlayerEquippedPet.where(:player_id => tar_player.id, :player_owned_pet_id => player_owned_pet.id).first
		if tar_element.nil? then return end
		
		if property == :Slot
			#since there is "index [:player_id,:player_owned_pet_id], unique: true", make sure nothing of same slot on player
			PlayerEquippedPet.where(:player_id => tar_player.id, :slot => value).each { |itr_prev_slot_item|
				if itr_prev_slot_item.id != tar_element.id then
					itr_prev_slot_item.destroy
				end
			}
			tar_element.slot = value
		else
			throw property
		end
		
		tar_element.save()
	end
	
	# -- Override
	def self.validate_list_element(itr)
		throw :OwnedID if !itr[:OwnedID].is_a?(Integer)
		throw :Slot if !itr[:Slot].is_a?(Integer)
	end
	
	# -- Override
	def self.create_playerblob_from_database(playerblob, tar_player, rbxid, dayid)
		tar_player.player_equipped_pets.each { |element|
			playerblob.EquippedPets.push({
				:OwnedID => element.player_owned_pet.ownedid,
				:Slot => element.slot
			})
		}
	end
	
	# -- Override
	def self.get_partial_for_rbxid(rbxid)
		return redis_get_obj(self.cache_partial_key_for_rbxid(rbxid))
	end
	
	# -- Override
	def self.write_partial_for_playerblob_rbxid(playerblob, rbxid)
		redis_set_obj(self.cache_partial_key_for_rbxid(rbxid), playerblob.EquippedPets, $PARTIAL_EXPIRE_TIME)
	end
	
	# -- Override
	def self.validate_properties_from_json(properties_list)
	end
end
