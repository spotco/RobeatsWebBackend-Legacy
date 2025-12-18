rbxid_to_best_rank = {};
WeeklyLeaderboard.where(:week_id=>422).each { |weekly_leaderboard|
    weekly_leaderboard.weekly_leaderboard_participations.each { |itr_participation|
        if itr_participation.reward_claimed == true
            tar_playerid = itr_participation.player_id;
            ranked_participation = WeeklyLeaderboardParticipation.get_ranked_participation_from_weekid_leaderboardid_playerid(
                weekly_leaderboard.week_id, 
                weekly_leaderboard.leaderboard_id, 
                tar_playerid
            );
            rank = ranked_participation.rank;
            rbxid = itr_participation.player.rbxid;
            if rbxid_to_best_rank[rbxid].nil? || rbxid_to_best_rank[rbxid] > rank
                rbxid_to_best_rank[rbxid] = rank;
            end
            puts "Player #{tar_playerid} has rank #{rank} in LB week:#{weekly_leaderboard.week_id} id:#{weekly_leaderboard.leaderboard_id}";
        end
    }
};
#dump rbxid_to_best_rank json
puts rbxid_to_best_rank.to_json;
nil