require_dependency 'playerblob_list_type'

class PlayerOwnedPet < ApplicationRecord
	extend PlayerblobListType

	# add_reference :player_owned_pets, :player, foreign_key: true
	# add_reference :player_owned_pets, :pet_database, foreign_key: true
	# add_column :player_owned_pets, :ownedid, :integer, :default => 0
	# add_column :player_owned_pets, :exp, :integer, :default => 0
	# add_column :player_owned_pets, :rank, :integer, :default => 0
	# add_column :player_owned_pets, :tradeable, :boolean, :default => true
	# 
	# add_index :player_owned_pets, [:player_id,:ownedid], unique: true

	belongs_to :pet_database
	belongs_to :player

	has_many :player_equipped_pet, dependent: :destroy
	has_many :player_loadouts, dependent: :destroy

	# -- Override
	def self.get_unique_key()
		return :OwnedID
	end

	# -- Override
	def self.changelist_add_item(item, tar_player, dayid)
		ownedid = item[:UniqueKey]
		petid = item[:Value][:PetID]

		tar_element = PlayerOwnedPet.find_or_create_by(
			:player_id => tar_player.id,
			:ownedid => ownedid
		)
		tar_element.pet_database_id = PetDatabase.petdatabase_id_for_petid(petid)
		
		tar_element.exp = item[:Value][:Exp].to_i
		tar_element.rank = item[:Value][:Rank].to_i
# 		
		if !tar_element.valid?
			throw tar_element.errors.full_messages
		end

		tar_element.save()
	end

	# -- Override
	def self.changelist_remove_item(item, tar_player, dayid)
 		ownedid = item[:UniqueKey]
 
 		tar_elements = PlayerOwnedPet.where(:player_id => tar_player.id, :ownedid => ownedid)
 		tar_elements.destroy_all()
	end

	# -- Override
	def self.changelist_modify_item(item, tar_player, dayid)
		ownedid = item[:UniqueKey]
		property = item[:Property]
		value = item[:Value]
		old_value = item[:OldValue]

		tar_element = PlayerOwnedPet.where(:player_id => tar_player.id, :ownedid => ownedid).first
		throw "no PlayerOwnedPet for rbxid(%d) ownedid(%d)" % [tar_player.rbxid, ownedid] if tar_element.nil?
		
		if property == :Exp
			tar_element.exp = value
		elsif property == :Rank
			tar_element.rank = value
		end

		tar_element.save()
	end

	# -- Override
	def self.validate_list_element(itr)
		throw :PetID if !itr[:PetID].is_a?(Integer)
		throw :OwnedID if !itr[:OwnedID].is_a?(Integer)
		throw :Exp if !itr[:Exp].is_a?(Integer)
		throw :Rank if !itr[:Rank].is_a?(Integer)
	end

	# -- Override
	def self.create_playerblob_from_database(playerblob, tar_player, rbxid, dayid)
		tar_player.player_owned_pets.each { |element|
			playerblob.OwnedPets.push({
				:OwnedID => element.ownedid,
				:PetID => element.pet_database.pet_id,
				:Exp => element.exp,
				:Rank => element.rank
			})
		}
	end

	# -- Override
	def self.get_partial_for_rbxid(rbxid)
		return redis_get_obj(self.cache_partial_key_for_rbxid(rbxid))
	end
	
	# -- Override
	def self.write_partial_for_playerblob_rbxid(playerblob, rbxid)
		redis_set_obj(self.cache_partial_key_for_rbxid(rbxid), playerblob.OwnedPets, $PARTIAL_EXPIRE_TIME)
	end
	
	# -- Override
	def self.validate_properties_from_json(properties_list)
	end
end
