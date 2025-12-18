tar_player = Player.where(:rbxname => "spotco").first;
tar_dance_ids = (157..158);
tar_dance_ids.each { |itr| 
  tar_dance_db = DanceDatabase.where(:dance_id => itr).first;
  tar_owned_dance = PlayerOwnedDance.find_or_create_by(:player_id => tar_player.id, :dance_database_id => tar_dance_db.id);
    if !tar_owned_dance.valid?
      throw tar_owned_dance.errors.full_messages;
    end
    tar_owned_dance.save();
}; 
redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(tar_player.rbxid,get_day_id()));
redis_del(PlayerOwnedDance.cache_partial_key_for_rbxid(tar_player.rbxid));
nil