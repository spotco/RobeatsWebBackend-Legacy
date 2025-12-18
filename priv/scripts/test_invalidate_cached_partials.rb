# PlayerEquippedElement.write_partial_for_playerblob_rbxid(Playerblob.__create_from_database_for_rbxid_dayid(103972519, get_day_id()),533026703)
# redis_del(PlayerEquipmentInventoryElement.cache_partial_key_for_rbxid(103972519))
# redis_del(PlayerEquippedElement.cache_partial_key_for_rbxid(103972519))
# redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(103972519,get_day_id()))
# PlayerEquippedElement.where(:player_id => 1)
# Playerblob.__create_from_database_for_rbxid_dayid(1, get_day_id())
# PlayerEquipmentInventoryElement.where(:player_id => 774713).each { |itr| puts itr.ownedid }
# 
# TEST invalidate cached partials:
tar_id = Player.where(:rbxname => "Player2").first.rbxid
playerblob = Playerblob.__create_from_database_for_rbxid_dayid(tar_id, get_day_id());
#playerblob.OwnedEquipment << {:EquipmentID=>68, :OwnedID=>2, :Upgrades=>[]};
playerblob.CraftingMaterials << {:ID=>30, :Count=>1}
Playerblob.__store_to_redis_for_rbxid_dayid(tar_id, get_day_id(), playerblob);
nil