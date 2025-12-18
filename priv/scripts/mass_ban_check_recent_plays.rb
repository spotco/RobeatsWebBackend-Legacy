whitelist = Set["Gearbeats", "osumaniaaa","Ascend_ant","Its_Rxi","WinterBreads","FaZerepellent2","scepuwu","txcisty","thursdaynite","Expandion","4t3x_textr1rB","bonnie2k2","kzhan345","Emiratess123","ASharpp","supermok","strong11123","Opalotic","VliXeS","k0n673b","robetasgodmanz","degalaxyge","xXVale2_Danz4Xx","Famiicxn","BloodDetector","Nullight","773zen","gamernarf", "EduKofMCPE","CursedPlague","xdavidtmr"]

def ban_playername(tar_name, notes)
  Player.where(:rbxname => tar_name).each { |tar_player|
    tar_player.banned = true;
    tar_player.warning = "Your account has been locked because of a suspicious play."
    tar_player.notes = notes
    tar_player.last_modified = Time.now.to_i
    tar_player.save();
    redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(tar_player.rbxid,get_day_id()));
    PlayerSongStat.where(:player_id => tar_player.id).each { |itr_playersongstat|
      pssredis_remove_playersongstat(itr_playersongstat.id)
    }
    PlayerSongStat.where(:player_id => tar_player.id).destroy_all;
    redis_del(PlayerSongStatCollection._redis_cache_key_for_rbxid(tar_player.rbxid));
    WeeklyLeaderboardParticipation.where(:player_id => tar_player.id).destroy_all;
  }
end

ActiveRecord::Base.logger.level = 1
rbxnames = {};
MatchEndEvtPlayer.joins(
  "JOIN players ON match_end_evt_players.player_id = players.id"
).joins(
  "JOIN song_databases ON song_databases.id = match_end_evt_players.song_database_id"
).where(
  "song_databases.difficulty > 18"
).where(
  "avg_ms_delta < 8"
).where(
  "avg_ms_delta_ct > 30"
).where(
  "accuracy > 0.99"
).where(
  "players.banned = false"
).each { |itr|
  if rbxnames[itr.player.rbxname].nil?
    rbxnames[itr.player.rbxname] = true
    equipment_count = 0
    upgrade_count = 0
    itr.player.player_equipment_inventory_elements.each { |itr_equipment|
     equipment_count = equipment_count + 1
     upgrade_count = upgrade_count + itr_equipment.player_equipment_inventory_element_upgrades.count
    }
    gear_power = equipment_count * 20 + upgrade_count * 5
    msg = "Src[%s] BanDay(%s) Name[%s] Age[%s] VIP[%s] Song[%.32s] Diff[%s] ms_stdev[%.2f] perfect_time[%.3s] gearpower[%s] acc[%.4f]\n" % [
      "mass_ban_v3",
      Time.now.to_date,
      itr.player.rbxname.ljust(25),
      (Time.now.to_date - itr.player.created_at.to_date).to_i.to_s.ljust(4),
      (itr.player.vip_day > 0).to_s.ljust(5),
      itr.song_database.songname.ljust(30),
      String(itr.song_database.difficulty).ljust(3),
      itr.avg_ms_delta,
      String(itr.perfect_time).ljust(3),
      String(gear_power).ljust(5),
      itr.accuracy
    ]
    if !whitelist.include?(itr.player.rbxname)
      print("BAN %s" % [msg])
      ban_playername(itr.player.rbxname, msg)
    else
      print("WHITELIST %s" % [msg])
    end
  end
}; nil
