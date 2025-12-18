names = [
  "spotco"
]

names.each { |name|
  Player.where(:rbxname => name).each { |tar_player|
    tar_player.player_equipped_elements.destroy_all()
    PlayerEquippedElement.write_partial_for_playerblob_rbxid(Playerblob.new,tar_player.rbxid)
    tar_player.player_equipment_inventory_elements.each { |gear|
      gear.player_equipment_inventory_element_upgrades.each { |upgrade|
        upgrade.destroy()
      }
    }
    tar_player.player_equipment_inventory_elements.destroy_all()
    PlayerEquipmentInventoryElement.write_partial_for_playerblob_rbxid(Playerblob.new,tar_player.rbxid)
    tar_player.player_song_inventory_elements.destroy_all()
    PlayerSongInventoryElement.write_partial_for_playerblob_rbxid(Playerblob.new,tar_player.rbxid)
    tar_player.tutorial_stage = 0
    tar_player.coin_currency = 0
    tar_player.star_currency = 0
    tar_player.mission_rank = 0
    tar_player.vip_day = 0
    tar_player.banned = false
    tar_player.challenge_pass_points = 0
    tar_player.challenge_pass_month = 0
    tar_player.challenge_pass_month_activated = false
    tar_player.challenge_pass_active_tier = 0
    tar_player.current_title_id = 0
    tar_player.player_settings = "{}"
    tar_player.collection_info_json = ""
    tar_player.art_evt_id = 0
    tar_player.song_launch_claimed_id = 0
    tar_player.note_fevericon = 0
    tar_player.login_month_id = 0
    tar_player.team_buff_weekid = 0
    PlayerLoadout.where(:player_id => tar_player.id).destroy_all
    PlayerLoadout.write_partial_for_playerblob_rbxid(Playerblob.new, tar_player.rbxid)
    PlayerTitle.where(:player_id => tar_player.id).destroy_all
    PlayerTitle.write_partial_for_playerblob_rbxid(Playerblob.new,tar_player.rbxid)
    tar_player.player_owned_materials.destroy_all()
    PlayerOwnedMaterial.write_partial_for_playerblob_rbxid(Playerblob.new,tar_player.rbxid)
    DailyMissionProgress.where(:player_id => tar_player.id).destroy_all
    WeeklyMissionProgress.where(:player_id => tar_player.id).destroy_all
    tar_player.player_owned_dances.destroy_all()
    PlayerOwnedDance.write_partial_for_playerblob_rbxid(Playerblob.new,tar_player.rbxid)
    tar_player.player_equipped_dances.destroy_all()
    PlayerEquippedDance.write_partial_for_playerblob_rbxid(Playerblob.new,tar_player.rbxid)
    PlayerOwnedPet.where(:player_id => tar_player.id).destroy_all;
    PlayerOwnedPet.write_partial_for_playerblob_rbxid(Playerblob.new,tar_player.rbxid)
    PlayerEquippedPet.write_partial_for_playerblob_rbxid(Playerblob.new,tar_player.rbxid)
    tar_player.save()
    redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(tar_player.rbxid,get_day_id()))
    WeeklyLeaderboardParticipation.where(:player_id => tar_player.id).destroy_all;
    tar_player.web_npcs.each { |webnpc| webnpc.blocked = true; webnpc.save() }
  }
}
