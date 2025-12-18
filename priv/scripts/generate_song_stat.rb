ActiveRecord::Base.logger.level = 1
PlayerSongStat.delete_all
tar_song_db_id = SongDatabase.where(:songid => 2).first.id
for i in 1000..1000000 do
  neu_stat = PlayerSongStat.new({
    :best_score => (rand * 100000).floor,
    :play_count => 1,
    :best_grade => 0,
    :best_score_time => DateTime.now,
    :best_play_json => "{}",
    :best_play_gear_json => "{}"
  })
  neu_stat.player_id = i
  neu_stat.song_database_id = tar_song_db_id
  if neu_stat.valid?
    neu_stat.save()
  end
  if i % 1000 == 0
    print("generated player(%d)\n" % [i])
    ActiveRecord::Base.logger.level = 0
  else
    ActiveRecord::Base.logger.level = 1
  end
end