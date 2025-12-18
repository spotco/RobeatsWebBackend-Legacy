tar_player = Player.where(:rbxname => "spotco").first;
tar_song = SongDatabase.where(:songname => "SantaTellMe1").first;
if tar_song.nil? 
  throw "invalid song"; 
end;
tar_inventory_element = PlayerSongInventoryElement.where(:player_id => tar_player.id).where(:song_database_id => tar_song.id).first;
if tar_inventory_element.nil?
  tar_inventory_element = PlayerSongInventoryElement.new
  tar_inventory_element.song_database_id = tar_song.id
  tar_inventory_element.player_id = tar_player.id
  tar_inventory_element.count = 0
  if !tar_inventory_element.valid?
    throw tar_inventory_element.errors.full_messages;
  end;
  tar_inventory_element.save();
  puts "player had no copies";
end;
tar_inventory_element.count = tar_inventory_element.count + 1;
puts "owned(%d)" % [tar_inventory_element.count];
tar_inventory_element.save();
redis_del(PlayerSongStatCollection._redis_cache_key_for_rbxid(tar_player.rbxid));
redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(tar_player.rbxid,get_day_id()))
redis_del(PlayerSongInventoryElement.cache_partial_key_for_rbxid(tar_player.rbxid))