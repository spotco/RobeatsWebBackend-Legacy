require_dependency 'bihash'

class TitleDatabase < ApplicationRecord
	# title_id
	# name
	has_many :player_titles

	@@database_id_to_title_id = BiHash.new
	
	def self.title_id_for_database_id(database_id)
		database_id = database_id.to_i
		if !@@database_id_to_title_id.contains_a(database_id)
			tar_title_db = TitleDatabase.where(:id => database_id).first
			if !tar_title_db.nil?
				@@database_id_to_title_id.set_a_b(database_id, tar_title_db.title_id)
			end
		end
		return @@database_id_to_title_id.get_a(database_id)
	end
	
	def self.database_id_for_title_id(title_id)
		title_id = title_id.to_i
		if !@@database_id_to_title_id.contains_b(title_id)
			tar_title_db = TitleDatabase.where(:title_id => title_id).first
			if !tar_title_db.nil?
				@@database_id_to_title_id.set_a_b(tar_title_db.id, title_id)
			end
		end
		return @@database_id_to_title_id.get_b(title_id)
	end
	
	def self.clear_cache()
		@@database_id_to_title_id.clear()
	end
end
