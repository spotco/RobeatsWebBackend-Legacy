SongDatabase.where("songid > 0").each { |itr_songdatabase|
  for i in 0..100 do
    itr_playersongstat_id = pssredis_get_playersongstat_id_nth_for_songid(i, SongDatabase.songkey_for_songdatabase_id(itr_songdatabase.id))
    itr_playersongstat = PlayerSongStat.where(:id => itr_playersongstat_id)
    if itr_playersongstat_id != -1 and itr_playersongstat.count == 0 then
      puts("removing (%s,%d)[%d]" % [itr_songdatabase.songname, i, itr_playersongstat_id])
      $redis_pss.zrem(pssredis_get_sortedset_key_for_songid(itr_songdatabase.songid), itr_playersongstat_id)
    end
  end
};
nil