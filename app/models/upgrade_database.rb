require_dependency 'bihash'

class UpgradeDatabase < ApplicationRecord
	# upgrade_id (integer)
	# name (string)
	
	@@upgrade_id_to_dbid = BiHash.new
	
	def self.upgrade_id_to_dbid(upgrade_id)
		if !@@upgrade_id_to_dbid.contains_a(upgrade_id)
			@@upgrade_id_to_dbid.set_a_b(upgrade_id, UpgradeDatabase.where(:upgrade_id => upgrade_id).first.id)
		end
		return @@upgrade_id_to_dbid.get_a(upgrade_id)
	end
	
	def self.dbid_to_upgrade_id(dbid)
		if !@@upgrade_id_to_dbid.contains_b(dbid)
			@@upgrade_id_to_dbid.set_a_b(UpgradeDatabase.where(:id => dbid).first.upgrade_id, dbid)
		end
		return @@upgrade_id_to_dbid.get_b(dbid)
	end
	
	def self.clear_cache()
		@@upgrade_id_to_dbid.clear()
	end
end
