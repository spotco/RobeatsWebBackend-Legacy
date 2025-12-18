class PlayerOwnedMaterial < ApplicationRecord
  extend PlayerblobListType

  # :count => integer

  belongs_to :player
  belongs_to :material_database

  # -- Override
	def self.get_unique_key()
		return :ID
	end

	# -- Override
	def self.changelist_add_item(item, tar_player, dayid) #
		key = item[:UniqueKey]
		count = item[:Value][:Count]

		tar_element = PlayerOwnedMaterial.find_or_create_by(
      :player_id => tar_player.id,
      :material_database_id => MaterialDatabase.material_id_to_dbid(key)
    )
		tar_element.count = count

		if !tar_element.valid?
			throw tar_element.errors.full_messages
		end

		tar_element.save()
	end

	# -- Override
	def self.changelist_remove_item(item, tar_player, dayid) #
		key = item[:UniqueKey]

		tar_elements = PlayerOwnedMaterial.where(
      :player_id => tar_player.id,
      :material_database_id => MaterialDatabase.material_id_to_dbid(key)
    )
		tar_elements.destroy_all()
	end

	# -- Override
	def self.changelist_modify_item(item, tar_player, dayid) #
		key = item[:UniqueKey]
		property = item[:Property]
		value = item[:Value]

		tar_element = PlayerOwnedMaterial.where(
      :player_id => tar_player.id,
      :material_database_id => MaterialDatabase.material_id_to_dbid(key)
    ).first
		throw "no PlayerOwnedMaterial for rbxid(%d) material_id(%d)" % [tar_player.rbxid, key] if tar_element.nil?

		if property == :Count
			tar_element.count = value
		else
			throw property
		end

		tar_element.save()
	end

	# -- Override
	def self.validate_list_element(itr) #
		throw :ID if !itr[:ID].is_a?(Integer)
		throw :Count if !itr[:Count].is_a?(Integer)
	end

	# -- Override
	def self.create_playerblob_from_database(playerblob, tar_player, rbxid, dayid) #
    tar_player.player_owned_materials.each { |element|
			next if element.count == 0
			playerblob.CraftingMaterials.push({
				:ID => element.material_database.material_id,
				:Count => element.count
			})
		}
	end
	
	# -- Override
	def self.get_partial_for_rbxid(rbxid)
		return redis_get_obj(self.cache_partial_key_for_rbxid(rbxid))
	end
	
	# -- Override
	def self.write_partial_for_playerblob_rbxid(playerblob, rbxid)
		redis_set_obj(self.cache_partial_key_for_rbxid(rbxid), playerblob.CraftingMaterials, $PARTIAL_EXPIRE_TIME)
	end
end
