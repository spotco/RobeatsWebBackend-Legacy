require_dependency 'bihash'

class MaterialDatabase < ApplicationRecord
	# :material_id => :integer
	# :name => string
	# :tier => integer
	# :material_type => integer
	
	has_many :player_owned_materials
	has_many :gear_shop_sales

	@@material_id_to_dbid = BiHash.new
	
	def self.update_material_id_to_db_cache(material_id)
		if !@@material_id_to_dbid.contains_a(material_id)
			tar_material_db = MaterialDatabase.where(:material_id => material_id).first
			if !tar_material_db.nil?
				@@material_id_to_dbid.set_a_b(material_id, tar_material_db.id)
			end
		end
	end
	
	def self.material_id_exists(material_id)
		MaterialDatabase.update_material_id_to_db_cache(material_id)
		return @@material_id_to_dbid.contains_a(material_id)
	end
	
	def self.material_id_to_dbid(material_id)
		MaterialDatabase.update_material_id_to_db_cache(material_id)
		return @@material_id_to_dbid.get_a(material_id)
	end

	def self.clear_cache()
		@@material_id_to_dbid.clear()
	end

end
