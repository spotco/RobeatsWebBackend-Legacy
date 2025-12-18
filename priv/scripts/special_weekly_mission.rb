require_dependency 'util'
tar_weeklymission = WeeklyMission.new()
tar_weeklymission.week_id = get_week()
tar_weeklymission.mission_id = 7
tar_weeklymission.song_database_id = nil
tar_weeklymission.mission_type = 4
tar_weeklymission.difficulty = 0
tar_weeklymission.count = 50
tar_weeklymission.players_required = 1
tar_weeklymission.reward_type = 4
tar_weeklymission.reward_amount = 1

tar_weeklymission.save()