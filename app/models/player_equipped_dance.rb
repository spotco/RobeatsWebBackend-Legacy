require_dependency 'playerblob_list_type'

class PlayerEquippedDance < ApplicationRecord
	extend PlayerblobListType
	
  #visible (boolean)
  
  belongs_to :player
  belongs_to :dance_database
	
	# -- Override
	def self.get_unique_key() 
		return :ID
	end
	
	# -- Override
	def self.changelist_add_item(item, tar_player, dayid)
		dance_id = item[:UniqueKey]
		
		tar_element = PlayerEquippedDance.find_or_create_by(
			:player_id => tar_player.id, 
			:dance_database_id => DanceDatabase.database_id_for_dance_id(dance_id)
		)
		
		if !tar_element.valid?
			throw tar_element.errors.full_messages
		end
		
		tar_element.save()
	end
	
	# -- Override
	def self.changelist_remove_item(item, tar_player, dayid)
		dance_id = item[:UniqueKey]
		tar_elements = PlayerEquippedDance.where(
			:player_id => tar_player.id, 
			:dance_database_id => DanceDatabase.database_id_for_dance_id(dance_id)
		)
		tar_elements.destroy_all()
	end
	
	# -- Override
	def self.changelist_modify_item(item, tar_player, dayid)
		dance_id = item[:UniqueKey]
		property = item[:Property]
		#value = item[:Value]
		
		tar_element = PlayerEquippedDance.where(
			:player_id => tar_player.id, 
			:dance_database_id => DanceDatabase.database_id_for_dance_id(dance_id)
		)
		throw "no PlayerEquippedDance for rbxid(%d) dance_id(%d)" % [tar_player.rbxid, dance_id] if tar_element.nil?
		
		#if property == :Count
		if false
		else
			throw property
		end
		
		tar_element.save()
	end
	
	# -- Override
	def self.validate_list_element(itr)
		throw :ID if !itr[:ID].is_a?(Integer)
	end
	
	# -- Override
	def self.create_playerblob_from_database(playerblob, tar_player, rbxid, dayid)
		tar_player.player_equipped_dances.each { |element| 
			playerblob.DanceEquipped.push({
					:ID => DanceDatabase.dance_id_for_database_id(element.dance_database_id)
			})
		}
	end
	
	# -- Override
	def self.get_partial_for_rbxid(rbxid)
		return redis_get_obj(self.cache_partial_key_for_rbxid(rbxid))
	end
	
	# -- Override
	def self.write_partial_for_playerblob_rbxid(playerblob, rbxid)
		redis_set_obj(self.cache_partial_key_for_rbxid(rbxid), playerblob.DanceEquipped, $PARTIAL_EXPIRE_TIME)
	end
end
