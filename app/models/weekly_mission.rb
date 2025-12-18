class WeeklyMission < ApplicationRecord	
	# :mission_id
	# :week_id
	# :mission_type
	# :difficulty
	# :count
	# :players_required
	# :reward_type
	# :reward_amount
	
	belongs_to :song_database, optional: true
end
