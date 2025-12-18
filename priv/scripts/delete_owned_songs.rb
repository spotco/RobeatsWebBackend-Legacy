#goldn1,2,3
#1261,1262,1263

#-----Delete song inventory code

ct=0
tar_id = 1261
PlayerSongInventoryElement.where(
  :song_database_id => SongDatabase._db_songdatabase_id_for_songkey(tar_id)
).each { |itr_song_inventory_element|
  tar_player = Player.where(:id => itr_song_inventory_element.player_id).first
  itr_song_inventory_element.destroy!
  redis_del(PlayerSongInventoryElement.cache_partial_key_for_rbxid(tar_player.rbxid))
  redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(tar_player.rbxid,get_day_id()))
  tar_player.last_modified = Time.now.to_i
  tar_player.save!
  ct=ct+1
  puts("[%d] deleting songkey[%d] player[%d]" % [ct,tar_id, tar_player.rbxid])
  sleep(0.1)
}


#-----Print count
tar_id = 1261
print PlayerSongInventoryElement.where(
  :song_database_id => SongDatabase._db_songdatabase_id_for_songkey(tar_id)
).count