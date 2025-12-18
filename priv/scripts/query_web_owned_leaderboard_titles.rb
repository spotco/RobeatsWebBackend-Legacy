target_rbxid = 717064198

TITLEID_TIER1 = 5
TITLEID_TIER2 = 6
TITLEID_TIER3 = 7
TITLEID_TIER4 = 8

PLACECOUNT_TIER1 = 1
PLACECOUNT_TIER2 = 20
PLACECOUNT_TIER3 = 50
PLACECOUNT_TIER4 = 200

has_tier1 = false
has_tier2 = false
has_tier3 = false
has_tier4 = false

tar_player = Player.where(:rbxid=>target_rbxid).first;
tar_playerid = tar_player.id;
WeeklyLeaderboardParticipation.where(:player_id => tar_playerid).order(created_at: :asc).each do |itr_participation|
    weekly_leaderboard = itr_participation.weekly_leaderboard;
    ranked_participation = WeeklyLeaderboardParticipation.get_ranked_participation_from_weekid_leaderboardid_playerid(
        weekly_leaderboard.week_id, 
        weekly_leaderboard.leaderboard_id, 
        tar_playerid
    );
    if !ranked_participation.nil?
        rank = ranked_participation.rank;
        if rank <= PLACECOUNT_TIER1
            has_tier1 = true;
        elsif rank <= PLACECOUNT_TIER2
            has_tier2 = true;
        elsif rank <= PLACECOUNT_TIER3
            has_tier3 = true;
        elsif rank <= PLACECOUNT_TIER4
            has_tier4 = true;
        end
        if has_tier1 && has_tier2 && has_tier3 && has_tier4
            break;
        end
        puts "Player #{tar_playerid} has rank #{rank} in LB week:#{weekly_leaderboard.week_id} id:#{weekly_leaderboard.leaderboard_id}";
    end
end;

should_own_titleids = [];
should_own_titleids << TITLEID_TIER1 if has_tier1;
should_own_titleids << TITLEID_TIER2 if has_tier2;
should_own_titleids << TITLEID_TIER3 if has_tier3;
should_own_titleids << TITLEID_TIER4 if has_tier4;

puts "local rbxid = #{target_rbxid}";
puts "local should_own_titleids = {#{should_own_titleids.join(',')}}";
nil