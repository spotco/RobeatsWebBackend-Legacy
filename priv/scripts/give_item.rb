tar_player = Player.where(:rbxid => 1).first;

# blue green orange purple red
#material_ids = [1,5,9,13,17] #small
#material_ids = [2,6,10,14,18] #medium
#material_ids = [3,7,11,15,19] #large
#material_ids = [4,8,12,16,20] #gem
#material_ids = [32,33] #boost protect

material_ids = [33]

material_ids.each { |tar_material_id|
  #tar_material_id = material_ids.sample()
  material_dbid = MaterialDatabase.material_id_to_dbid(tar_material_id)
  owned_material = PlayerOwnedMaterial.where(:player_id => tar_player.id).where(:material_database_id => material_dbid).first
  if owned_material.nil?
    owned_material = PlayerOwnedMaterial.new()
    owned_material.player_id = tar_player.id
    owned_material.material_database_id = material_dbid
    owned_material.count = 0
  end
  count_pre = owned_material.count
  owned_material.count = 50
  owned_material.save()
  print("materialid ", tar_material_id, " pre ", count_pre ," count ", owned_material.count, "\n")
}
tar_player.last_modified = Time.now.to_i
tar_player.save()
redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(tar_player.rbxid,get_day_id()))
redis_del(PlayerOwnedMaterial.cache_partial_key_for_rbxid(tar_player.rbxid))
nil
