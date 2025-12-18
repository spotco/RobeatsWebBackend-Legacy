require_dependency 'player_song_stat_redis'
song_keys = [
397,303,130,
];
song_keys.each { |song_key|
  song_database = SongDatabase.where(:songid => song_key).first;
  song_database.max_score_player_song_stat_id = nil;
  song_database.naked_max_score_player_song_stat_id = nil;
  song_database.save!
  song_database_id = song_database.id;
  count = PlayerSongStat.where(:song_database_id => song_database_id).count
  while count > 1 do 
    ActiveRecord::Base.connection.execute("DELETE FROM player_song_stats WHERE id IN (SELECT id FROM player_song_stats WHERE song_database_id = %d LIMIT 1000)"%[song_database_id]) 
    puts("remaining(",song_key,")",count)
    count -= 1000
  end
  count = PlayerSongStat.where(:song_database_id => song_database_id).count
  while count > 1 do 
    ActiveRecord::Base.connection.execute("DELETE FROM player_song_stats WHERE id IN (SELECT id FROM player_song_stats WHERE song_database_id = %d LIMIT 1000)"%[song_database_id]) 
    puts("remaining(",song_key,")",count)
    count = PlayerSongStat.where(:song_database_id => song_database_id).count
  end
  pssredis_delete_sortedset_for_songid(song_database.songid)
  sleep(0.1)
}