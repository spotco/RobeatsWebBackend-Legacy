title_id = 16 #beta
player_rbxid = 103972519 #spotco

tar_player = Player.where(:rbxid => player_rbxid).first
if !tar_player.nil?
  tar_element = PlayerTitle.where(
    :player_id => tar_player.id
  )
  tar_element.destroy_all

  redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(tar_player.rbxid,get_day_id()))
  redis_del(PlayerTitle.cache_partial_key_for_rbxid(tar_player.rbxid))
end