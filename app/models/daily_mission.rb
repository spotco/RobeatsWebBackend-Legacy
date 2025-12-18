class DailyMission < ApplicationRecord	
	# :mission_id
	# :day
	# :mission_type
	# :difficulty
	# :count
	# :players_required
	# :reward_type
	# :reward_amount
	
	belongs_to :song_database, optional: true
end
