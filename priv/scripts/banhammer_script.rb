playernames = [
	1
]

def ban_playername(tar_name)
  Player.where(:rbxid => tar_name).each { |tar_player|
    tar_player.banned = true;
    tar_player.warning = "Your account has been locked for participating in a suspicious transaction. Please open a ticket to appeal.";
    tar_player.notes = "new account with over 100k coins auto lock"
    tar_player.last_modified = Time.now.to_i
    tar_player.save();
    redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(tar_player.rbxid,get_day_id()));
    PlayerSongStat.where(:player_id => tar_player.id).each { |itr_playersongstat|
      pssredis_remove_playersongstat(itr_playersongstat.id)
    }
    PlayerSongStat.where(:player_id => tar_player.id).destroy_all;
    redis_del(PlayerSongStatCollection._redis_cache_key_for_rbxid(tar_player.rbxid));
    WeeklyLeaderboardParticipation.where(:player_id => tar_player.id).destroy_all;
    tar_player.web_npcs.each { |webnpc| webnpc.blocked = true; webnpc.save() }
  }
end

ActiveRecord::Base.logger.level = 1
playernames.each {|itr|
  ban_playername(itr)
  puts("Banned(%s)"%[itr])
}