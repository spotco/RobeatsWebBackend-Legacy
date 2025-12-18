#WeeklyLeaderboardParticipation.destroy_all
my_player_rbxid = 4631531021
player_entered_ct = 0
WeeklyLeaderboard.where(:week_id => get_week()).each { |itr_leaderboard|
  if player_entered_ct < 4
    tar_player = Player.where(:rbxid => my_player_rbxid).first
    if !tar_player.nil?
      neu_participation = WeeklyLeaderboardParticipation.new()
      neu_participation.weekly_leaderboard_id = itr_leaderboard.id
      neu_participation.player_id = tar_player.id
      neu_participation.attempts = Random.rand(20) + 1
      neu_participation.best_score = 150000
      neu_participation.best_gearmult = Float(Random.rand(100)) / 50
      neu_participation.best_accuracy = Float(Random.rand(100)) / 100
      neu_participation.save()
      player_entered_ct = player_entered_ct + 1
    end
  end
  ct_max = 200
  (1..ct_max).each { |i|
    tar_player = Player.where(:id => i).first
    if !tar_player.nil? && tar_player.rbxid != my_player_rbxid
      begin
        neu_participation = WeeklyLeaderboardParticipation.new()
        neu_participation.weekly_leaderboard_id = itr_leaderboard.id
        neu_participation.player_id = tar_player.id
        neu_participation.attempts = Random.rand(20) + 1
        neu_participation.best_score = 100000 + Random.rand(100000)
        neu_participation.best_gearmult = Float(Random.rand(100)) / 50
        neu_participation.best_accuracy = Float(Random.rand(100)) / 100
        neu_participation.save()
      rescue => e
      end
    end
  }
}