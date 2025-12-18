require "util"
tar_player = Player.where(:rbxname => "robeats_dev3").first
tar_player.mission_rank = 0
tar_player.team_contribution_cap_daily_song_mission = 0
tar_player.coin_currency = 0
tar_player.star_currency = 0
tar_player.save!

tar_daily_missions = DailyMission.where(:day=> get_day_id())
tar_daily_missions.each do |mission|
    tar_daily_mission_progress = DailyMissionProgress.where(:player_id => tar_player.id, :daily_mission_id => mission.id).first
    if tar_daily_mission_progress.nil?
        tar_daily_mission_progress = DailyMissionProgress.new
        tar_daily_mission_progress.player_id = tar_player.id
        tar_daily_mission_progress.daily_mission_id = mission.id
        tar_daily_mission_progress.day = get_day_id()
    end
    tar_daily_mission_progress.completed = false
    tar_daily_mission_progress.count = 9999
    tar_daily_mission_progress.save!
end

tar_weekly_missions = WeeklyMission.where(:week_id=> get_week())
tar_weekly_missions.each do |mission|
    tar_weekly_missions = WeeklyMissionProgress.where(:player_id => tar_player.id, :weekly_mission_id => mission.id).first
    if tar_weekly_missions.nil?
        tar_weekly_missions = WeeklyMissionProgress.new
        tar_weekly_missions.player_id = tar_player.id
        tar_weekly_missions.weekly_mission_id = mission.id
        tar_weekly_missions.week_id = get_week()
    end
    tar_weekly_missions.completed = false
    tar_weekly_missions.count = 9999
    tar_weekly_missions.save!
end

redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(tar_player.rbxid,get_day_id()))
nil