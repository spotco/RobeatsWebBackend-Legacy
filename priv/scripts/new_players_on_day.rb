day = "2020-08-30".to_time.utc
puts day
start_time = day.beginning_of_day
end_time = day.end_of_day
Player.where("created_at BETWEEN ? AND ?",start_time,end_time).count