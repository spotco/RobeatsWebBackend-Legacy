require "util";
ActiveRecord::Base.logger.level = 1;
week_id = get_week() - 1;
while week_id >= 321 do
    WeeklyMission.where(:week_id => week_id, :mission_type => 8).each do |mission|
        puts "\"total_score_mission_leaderboard_%d_%d\"," % [mission.song_database.songid, mission.week_id]
        puts "\"gear_power_mission_leaderboard_%d_%d\"," % [mission.song_database.songid, mission.week_id]
    end;
    week_id = week_id - 1;
end;
nil

=begin
local keys = {
"total_score_mission_leaderboard_71_328",
"gear_power_mission_leaderboard_71_328",
"total_score_mission_leaderboard_1477_328",
"gear_power_mission_leaderboard_1477_328",
"total_score_mission_leaderboard_1159_327",
"gear_power_mission_leaderboard_1159_327",
"total_score_mission_leaderboard_1121_327",
"gear_power_mission_leaderboard_1121_327",
"total_score_mission_leaderboard_167_326",
"gear_power_mission_leaderboard_167_326",
"total_score_mission_leaderboard_1567_326",
"gear_power_mission_leaderboard_1567_326",
"total_score_mission_leaderboard_422_325",
"gear_power_mission_leaderboard_422_325",
"total_score_mission_leaderboard_490_325",
"gear_power_mission_leaderboard_490_325",
"total_score_mission_leaderboard_378_324",
"gear_power_mission_leaderboard_378_324",
"total_score_mission_leaderboard_536_324",
"gear_power_mission_leaderboard_536_324",
"total_score_mission_leaderboard_658_323",
"gear_power_mission_leaderboard_658_323",
"total_score_mission_leaderboard_221_323",
"gear_power_mission_leaderboard_221_323",
"total_score_mission_leaderboard_518_322",
"gear_power_mission_leaderboard_518_322",
"total_score_mission_leaderboard_1297_322",
"gear_power_mission_leaderboard_1297_322",
}
function starts_with(src,start)
    return src:sub(1, #start) == start
end
local ds = game:GetService("DataStoreService"):GetDataStore("MissionLeaderboardDatastore");
local _playerid_to_top_place_totalscore = {}
local _playerid_to_top_place_gearpower = {}
for i=1,#keys do
    local key = keys[i]
    local is_total_score = false
    local is_gear_power = false
    if starts_with(key,"total_score") then
        is_total_score = true
    elseif starts_with(key,"gear_power") then
        is_gear_power = true
    end
    local function add_to_top_place(has_player, player, place)
        if has_player then
            local playerid_key = tostring(player.ID)
            if is_total_score then
                if _playerid_to_top_place_totalscore[playerid_key] == nil then
                    _playerid_to_top_place_totalscore[playerid_key] = place
                end
                _playerid_to_top_place_totalscore[playerid_key] = math.min(_playerid_to_top_place_totalscore[playerid_key], place)
            elseif is_gear_power then
                if _playerid_to_top_place_gearpower[playerid_key] == nil then
                    _playerid_to_top_place_gearpower[playerid_key] = place
                end
                _playerid_to_top_place_gearpower[playerid_key] = math.min(_playerid_to_top_place_gearpower[playerid_key], place)
            end
        end
    end
    local data = ds:GetAsync(key)
    for place,entry in pairs(data) do
        add_to_top_place(entry.HasPlayer1, entry.Player1, place)
        add_to_top_place(entry.HasPlayer2, entry.Player2, place)
        add_to_top_place(entry.HasPlayer3, entry.Player3, place)
        add_to_top_place(entry.HasPlayer4, entry.Player4, place)
    end
    wait(0.5)
end
print("---TOTALSCORE---")
print(game:GetService("HttpService"):JSONEncode(_playerid_to_top_place_totalscore))
print("---GEARPOWER---")
print(game:GetService("HttpService"):JSONEncode(_playerid_to_top_place_gearpower))
=end
