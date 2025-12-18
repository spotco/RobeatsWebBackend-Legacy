title_id = 3
player_names = [
2517715868
]

player_names.each { |itr_id|
  tar_player = Player.where(:rbxid => itr_id).first
  if !tar_player.nil?
    tar_element = PlayerTitle.find_or_create_by(
      :player_id => tar_player.id, 
      :title_database_id => TitleDatabase.database_id_for_title_id(title_id)
    )

    if !tar_element.valid?
      throw tar_element.errors.full_messages
    end

    tar_element.save()
    redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(tar_player.rbxid,get_day_id()))
    redis_del(PlayerTitle.cache_partial_key_for_rbxid(tar_player.rbxid))
  end
}