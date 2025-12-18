require_dependency 'bihash'

class DanceDatabase < ApplicationRecord
		# add_column :dance_databases, :dance_id, :int, :default => 0
		# add_column :dance_databases, :name, :string, :default => ""
		# add_column :dance_databases, :default, :boolean, :default => false
		# add_column :dance_databases, :rarity, :int, :default => 0	
		
	has_many :player_dances

	@@database_id_to_dance_id = BiHash.new
	
	def self.dance_id_for_database_id(database_id)
		if !@@database_id_to_dance_id.contains_a(database_id)
			tar_dance_db = DanceDatabase.where(:id => database_id).first
			if !tar_dance_db.nil?
				@@database_id_to_dance_id.set_a_b(database_id, tar_dance_db.dance_id)
			end
		end
		return @@database_id_to_dance_id.get_a(database_id)
	end
	
	def self.database_id_for_dance_id(dance_id)
		if !@@database_id_to_dance_id.contains_b(dance_id)
			tar_dance_db = DanceDatabase.where(:dance_id => dance_id).first
			if !tar_dance_db.nil?
				@@database_id_to_dance_id.set_a_b(tar_dance_db.id, dance_id)
			end
		end
		return @@database_id_to_dance_id.get_b(dance_id)
	end
	
	def self.clear_cache()
		@@database_id_to_dance_id.clear()
	end
		
end
