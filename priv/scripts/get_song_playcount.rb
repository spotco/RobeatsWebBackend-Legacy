song_keys = [
938,939,940,941,942,943,944,945,946,947,948,949,950,951,952,953,954,955,956,957,958,959,960,961,
];
song_keys.each { |song_key|
  song_database = SongDatabase.where(:songid => song_key).first
  song_database_id = song_database.id;
  result = ActiveRecord::Base.connection.execute(
    "SELECT SUM(play_count) FROM player_song_stats WHERE song_database_id = %d" % [song_database_id]
  );
  unique_play_count = PlayerSongStat.where(:song_database_id => song_database_id).count
  total_play_count = result[0]["sum"]
  if total_play_count.nil? then
    total_play_count = 0
  end
  puts "%s Unique(%d) Total(%d)" % [song_database.songname, unique_play_count, total_play_count]
}