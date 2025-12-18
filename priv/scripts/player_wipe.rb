names = [
  "NoOneLikesThisName"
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
    tar_player.coin_currency = 0
    tar_player.star_currency = 0
    tar_player.banned = false
    tar_player.warning = "Your character has been reset because of exploit activity."
    tar_player.has_warning = true
    tar_player.challenge_pass_points = 0
    tar_player.challenge_pass_month = 0
    tar_player.challenge_pass_month_activated = false
    tar_player.challenge_pass_active_tier = 0
    tar_player.current_title_id = 0
    tar_player.player_owned_materials.destroy_all()
    PlayerOwnedMaterial.write_partial_for_playerblob_rbxid(Playerblob.new,tar_player.rbxid)
    tar_player.save()
    redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(tar_player.rbxid,get_day_id()))
    PlayerSongStat.where(:player_id => tar_player.id).each { |itr_playersongstat|
      pssredis_remove_playersongstat(itr_playersongstat.id)
    }
    PlayerSongStat.where(:player_id => tar_player.id).destroy_all;
    redis_del(PlayerSongStatCollection._redis_cache_key_for_rbxid(tar_player.rbxid));
    WeeklyLeaderboardParticipation.where(:player_id => tar_player.id).destroy_all;
    tar_player.web_npcs.each { |webnpc| webnpc.blocked = true; webnpc.save() }
  }
}
