songkey = 236;
pss = PlayerSongStat.where(:id => PlayerSongStat.get_first_ranked_playersongstat_id(SongDatabase.songdatabase_id_for_songkey(songkey))).first;
puts pss.best_score;
puts JSON.parse(pss.best_play_json, {:symbolize_names => true})[:naked_score];
puts Float(pss.best_score) / JSON.parse(pss.best_play_json, {:symbolize_names => true})[:naked_score];
puts pss.player.rbxname;
nil