PlayerOwnedMaterial.where("count > 5000").each { |itr|
  tar_player = Player.where(:rbxid => itr.player.rbxid).first
  ct_pre = itr.count
  itr.count = 25
  itr.save()
  tar_player.warning = "[%s] Remove[%d] Ct[%d]" % [Time.now, itr.material_database.material_id, ct_pre]
  tar_player.last_modified = Time.now.to_i
  tar_player.save()
  redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(tar_player.rbxid,get_day_id()))
  redis_del(PlayerOwnedMaterial.cache_partial_key_for_rbxid(tar_player.rbxid))
  puts(tar_player.warning)
};
nil

MarketplaceSale.where("count > 500").each {|itr|
  tar_player = Player.where(:rbxid => itr.player.rbxid).first
  ct_pre = itr.count
  itr.count = 5
  itr.save()
  tar_player.warning += " {MKT [%s] Remove[%d] Ct[%d]}" % [Time.now, itr.material_database.material_id, ct_pre]
  tar_player.last_modified = Time.now.to_i
  tar_player.save()
  redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(tar_player.rbxid,get_day_id()))
  redis_del(MarketplaceSale.cache_partial_key_for_rbxid(tar_player.rbxid))
  puts(tar_player.warning)
};
nil

mini_material_id_set = {}
MaterialDatabase.where(:material_type => 4).each { |itr|
  mini_material_id_set[itr.id] = true
};
PlayerOwnedMaterial.where("count > 250").where(:material_database_id => mini_material_id_set.keys).each { |itr|
  tar_player = Player.where(:rbxid => itr.player.rbxid).first
  ct_pre = itr.count
  itr.count = 25
  itr.save()
  tar_player.warning += "{ MINV[%s] Remove[%d] Ct[%d]}" % [Time.now, itr.material_database.material_id, ct_pre]
  tar_player.last_modified = Time.now.to_i
  tar_player.save()
  redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(tar_player.rbxid,get_day_id()))
  redis_del(PlayerOwnedMaterial.cache_partial_key_for_rbxid(tar_player.rbxid))
  puts(tar_player.rbxname, ct_pre, tar_player.warning)
}

blueprint_material_id_set = {}
MaterialDatabase.where(:material_type => 3).each { |itr|
  blueprint_material_id_set[itr.material_id] = true
};
PlayerOwnedMaterial.where("count > 250").where(:material_database_id => blueprint_material_id_set.keys).each { |itr|
  tar_player = Player.where(:rbxid => itr.player.rbxid).first
  ct_pre = itr.count
  itr.count = 25
  #itr.save()
  tar_player.warning += "{ BINV[%s] Remove[%d] Ct[%d]}" % [Time.now, itr.material_database.material_id, ct_pre]
  tar_player.last_modified = Time.now.to_i
  #tar_player.save()
  #redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(tar_player.rbxid,get_day_id()))
  #redis_del(PlayerOwnedMaterial.cache_partial_key_for_rbxid(tar_player.rbxid))
  puts(tar_player.rbxname, itr.material_database.name, ct_pre, tar_player.warning)
}

boost_prot_material_id_set = {}
boost_prot_material_id_set[32] = true
boost_prot_material_id_set[33] = true
PlayerOwnedMaterial.where("count > 750").where(:material_database_id => boost_prot_material_id_set.keys).each { |itr|
  tar_player = Player.where(:rbxid => itr.player.rbxid).first
  ct_pre = itr.count
  itr.count = 25
  itr.save()
  tar_player.warning += "{ UINV[%s] Remove[%d] Ct[%d]}" % [Time.now, itr.material_database.material_id, ct_pre]
  tar_player.last_modified = Time.now.to_i
  tar_player.save()
  redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(tar_player.rbxid,get_day_id()))
  redis_del(PlayerOwnedMaterial.cache_partial_key_for_rbxid(tar_player.rbxid))
  puts(tar_player.rbxname, itr.material_database.name, ct_pre, tar_player.warning)
}

gem_id_set = {}
gem_id_set[4] = true
gem_id_set[8] = true
gem_id_set[12] = true
gem_id_set[16] = true
gem_id_set[20] = true
PlayerOwnedMaterial.where("count > 750").where(:material_database_id => gem_id_set.keys).each { |itr|
  tar_player = Player.where(:rbxid => itr.player.rbxid).first
  ct_pre = itr.count
  itr.count = 25
  itr.save()
  tar_player.warning += "{ GINV[%s] Remove[%d] Ct[%d]}" % [Time.now, itr.material_database.material_id, ct_pre]
  tar_player.last_modified = Time.now.to_i
  tar_player.save()
  redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(tar_player.rbxid,get_day_id()))
  redis_del(PlayerOwnedMaterial.cache_partial_key_for_rbxid(tar_player.rbxid))
  puts(tar_player.rbxname, itr.material_database.name, ct_pre, tar_player.warning)
}