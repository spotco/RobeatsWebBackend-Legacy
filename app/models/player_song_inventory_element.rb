require_dependency 'playerblob_list_type'
require_dependency 'redisutil'

class PlayerSongInventoryElement < ApplicationRecord
	extend PlayerblobListType
	
  # :count

  belongs_to :song_database
  belongs_to :player
	
	# -- Override
	def self.get_unique_key()
		return :Key 
	end
	
	# -- Override
	def self.changelist_add_item(item, tar_player, dayid)
		key = item[:UniqueKey]
		count = item[:Value][:Count]
		
		tar_element = PlayerSongInventoryElement.find_or_create_by(:player_id => tar_player.id, :song_database_id => SongDatabase.songdatabase_id_for_songkey(key))
		tar_element.count = count
		
		if !tar_element.valid?
			throw tar_element.errors.full_messages
		end
		
		tar_element.save()
	end
	
	# -- Override
	def self.changelist_remove_item(item, tar_player, dayid)
		key = item[:UniqueKey]
		
		tar_elements = PlayerSongInventoryElement.where(:player_id => tar_player.id, :song_database_id => SongDatabase.songdatabase_id_for_songkey(key))
		tar_elements.destroy_all()
	end
	
	# -- Override
	def self.changelist_modify_item(item, tar_player, dayid)
		key = item[:UniqueKey]
		property = item[:Property]
		value = item[:Value]
		
		tar_element = PlayerSongInventoryElement.where(:player_id => tar_player.id, :song_database_id => SongDatabase.songdatabase_id_for_songkey(key)).first
		throw "no PlayerSongInventoryElement for rbxid(%d) songkey(%d)" % [tar_player.rbxid, key] if tar_element.nil?
		
		if property == :Count
			tar_element.count = value
		else
			throw property
		end
		
		tar_element.save()
	end
	
	# -- Override
	def self.validate_list_element(itr)
		throw :Key if !itr[:Key].is_a?(Integer)
		throw :Count if !itr[:Count].is_a?(Integer)
	end
	
	# -- Override
	def self.create_playerblob_from_database(playerblob, tar_player, rbxid, dayid)
		tar_player.player_song_inventory_elements.each { |element|
			next if element.count == 0
			playerblob.SongInventory.push({
				:Key => element.song_database.songid,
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
		redis_set_obj(self.cache_partial_key_for_rbxid(rbxid), playerblob.SongInventory, $PARTIAL_EXPIRE_TIME)
	end
end
