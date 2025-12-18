def ban_playername(tar_name)
  Player.where(:rbxname => tar_name).each { |tar_player|
    tar_player.banned = true;
    tar_player.warning = "Your account has been locked because of potential exploit activity.";
    tar_player.notes = "songplayerstat invalid ban"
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

SongDatabase.where("songid IS NOT NULL").where("songid != 0").each { |itr|
  if pssredis_get_sortedset_count_for_songid(itr.songid) > 100
    (0..20).each { |i|
      pss = PlayerSongStat.where(:id => pssredis_get_playersongstat_id_nth_for_songid(i, itr.songid)).first;
      if !pss.nil?
        gear_mult = Float(pss.best_score) / JSON.parse(pss.best_play_json, {:symbolize_names => true})[:naked_score];
        if gear_mult < 1
          puts "(%s)[%s] %.2f" % [pss.player.rbxname, pss.song_database.songname, gear_mult];
          ban_playername(pss.player.rbxname);
        end
      end
    };
  end
};
nil