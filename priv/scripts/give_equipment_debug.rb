tar_player = Player.where(:rbxid =>103972519).first
tar_equipment = tar_player.player_equipment_inventory_elements.last
tar_equipment.equipment_database_id = EquipmentDatabase.where(:equipmentid => 153).first.id
tar_equipment.save!
redis_del(PlayerEquipmentInventoryElement.cache_partial_key_for_rbxid(tar_player.rbxid))
redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(tar_player.rbxid,get_day_id()))