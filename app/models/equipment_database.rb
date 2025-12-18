require_dependency 'redisutil'

class EquipmentDatabase < ApplicationRecord
  # :equipmentid (integer)
  # :name (string)
  # :slot (integer)
  # :gearpower (integer)
  # :tier (integer)
  # :craftable (boolean)
  
  has_many :player_equipment_inventory_elements
  
  def self.get_create_equipmentdatabase(equipmentid)
    tar_equipmentdatabase = EquipmentDatabase.find_by(equipmentid: equipmentid)
    if tar_equipmentdatabase == nil
      tar_equipmentdatabase = EquipmentDatabase.new()
      tar_equipmentdatabase.equipmentid = equipmentid
      if tar_equipmentdatabase.valid? == false
        throw tar_equipmentdatabase.errors.full_messages
      end
      tar_equipmentdatabase.save()
    end
    return tar_equipmentdatabase
  end
  
	# TODO-- convert this to bihash
	def self.redis_cache_key(equipmentid) return "EquipmentID(%d)_EquipmentDatabaseID" % [equipmentid] end
	def self.clear_cache()
		EquipmentDatabase.all.each { |itr|
			redis_del(EquipmentDatabase.redis_cache_key(itr.equipmentid))
		}
	end
	
	def self.equipmentdatabase_id_for_equipmentid(equipmentid)
		rtv = redis_get(EquipmentDatabase.redis_cache_key(equipmentid))
		return rtv.to_i if !rtv.nil?
		tar_equipmentdatabase = EquipmentDatabase.where(:equipmentid => equipmentid).first
		throw "cannot find equipmentid(%d)" % [equipmentid] if tar_equipmentdatabase.nil?
		redis_set(EquipmentDatabase.redis_cache_key(equipmentid), tar_equipmentdatabase.id)
		return tar_equipmentdatabase.id
	end
	
	
end
