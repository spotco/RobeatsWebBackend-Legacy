require_dependency 'bihash'

class PetDatabase < ApplicationRecord
	# add_column :pet_databases, :pet_id, :integer, :default => 0
	# add_column :pet_databases, :name, :string, :default => ""
	# add_column :pet_databases, :rarity, :integer, :default => 0
	# add_reference :pet_databases, :material_database, foreign_key: true
	# add_index :pet_databases, [:pet_id], unique: true
	
	has_many :player_owned_pet

	@@cache = BiHash.new
	
	def self.petid_for_petdatabase_id(database_id)
		if !@@cache.contains_a(database_id)
			tar_pet_db = PetDatabase.where(:id => database_id).first
			if !tar_pet_db.nil?
				@@cache.set_a_b(database_id, tar_pet_db.pet_id)
			end
		end
		return @@cache.get_a(database_id)
	end
	
	def self.petdatabase_id_for_petid(pet_id)
		if !@@cache.contains_b(pet_id)
			tar_pet_db = PetDatabase.where(:pet_id => pet_id).first
			if !tar_pet_db.nil?
				@@cache.set_a_b(tar_pet_db.id, pet_id)
			end
		end
		return @@cache.get_b(pet_id)
	end
	
	def self.clear_cache()
		@@cache.clear()
	end
		
end
