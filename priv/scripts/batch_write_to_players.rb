last_id = Player.last.id
step_amt = 250
(0..last_id).step(step_amt).each { |i|
  ActiveRecord::Base.connection.execute("UPDATE players SET team_buff_weekid = 0, team_buff_color = 0, team_buff_level = 0 WHERE id >= %d AND id < %d" % [i, i+step_amt])
  puts("writing:", i)
	sleep(0.1)
}