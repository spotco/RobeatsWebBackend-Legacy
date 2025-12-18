$tar_evtid = 3010;
names = [];
ids = {};
def ban_playername(tar_name)
  Player.where(:rbxname => tar_name).each { |tar_player|
    tar_player.banned = true;
    tar_player.warning = "Your account has been locked because exploit activity.";
    tar_player.notes = "ban_reportevt(%d)" % [$tar_evtid]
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
end;
ReportEvent.where(:evtid => $tar_evtid).each { |itr|
  if !ids.key?(itr.param1)
    ids[itr.param1] = true
    tar_player = Player.where(:rbxid => itr.param1).first
    if !tar_player.banned
      names << tar_player.rbxname
    end
  end
};
names.each { |itr|
  ban_playername(itr)
	puts("banning: %s" % [itr])
}