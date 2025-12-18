song_keys = [
    397,303,130,
];
song_keys.each { |song_key|
    song_database = SongDatabase.where(:songid => song_key).first;
    player_song_stat_max_id = PlayerSongStat.get_first_ranked_playersongstat_id(SongDatabase.songdatabase_id_for_songkey(song_database.songid))
    player_song_stat_max = PlayerSongStat.where(:id => player_song_stat_max_id).first
    if !player_song_stat_max.nil? then
        player_max = player_song_stat_max.player
        player_max_name = player_max.rbxname
        player_max_rbxid = player_max.rbxid
        player_max_score = player_song_stat_max.best_score
        
        player_max_nakedscore = player_song_stat_max.best_naked_score
        
        song_database.max_score = player_max_score
        song_database.max_score_player_song_stat_id = player_song_stat_max_id
        song_database.naked_max_score = player_max_nakedscore
        song_database.naked_max_score_player_song_stat_id = player_song_stat_max_id
        song_database.save()
        
        print "song[%d](%s) score_max(%d) naked_max(%d)\n\tmult(%.2f)[%s]\n" % [
            song_database.songid, 
            song_database.songname, 
            player_max_score, 
            player_max_nakedscore,
            Float(player_max_score) / player_max_nakedscore,
            player_song_stat_max.player.rbxname
        ]
    end
    sleep(0.1)
};
nil