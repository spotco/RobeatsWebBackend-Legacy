week_id = 425;
leaderboard_id = 7;
entries = [];
ct = 0;
WeeklyLeaderboard.where(:week_id=>week_id, :leaderboard_id=>leaderboard_id).each { |weekly_leaderboard|
    song_key = weekly_leaderboard.song_database.songid;
    weekly_leaderboard.weekly_leaderboard_participations.each { |itr_participation|
        player = itr_participation.player;
        if itr_participation.attempts <= 0 then
            next;
        end
        ranked_participation = WeeklyLeaderboardParticipation.get_ranked_participation_from_weekid_leaderboardid_playerid(
            weekly_leaderboard.week_id, 
            weekly_leaderboard.leaderboard_id, 
            itr_participation.player_id
        );
        entries << {
            :ScoreSetTime => 0,
            :RewardClaimed => false,
            :SongIndex => leaderboard_id,
            :LeaderboardSongInfoScore => {
                :GearMult => itr_participation.best_gearmult,
                :Score => itr_participation.best_score,
                :Valid => true,
                :Place => ranked_participation.rank,
                :RbxID => player.rbxid,
                :PlayerName => player.rbxname,
                :Attempts => itr_participation.attempts
            },
            :SongKey => song_key,
            :WeekId => weekly_leaderboard.week_id
        };
        ct += 1;
        # if ct >= 3 then
        #     break;
        # end
    }
};
sorted_entries = entries.sort_by { |entry| entry[:LeaderboardSongInfoScore][:Place] };
puts sorted_entries.to_json;
nil