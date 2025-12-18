class MissionMpRewardPlayerblob < ActiveRecord::Migration[5.1]
	def change
		change_table :players, :bulk => true do |t|
			t.integer :mission_mp_reward_flag
			t.integer :mission_mp_reward_day_id
		end
		change_column_default :players, :mission_mp_reward_flag, from: nil, to: 0
		change_column_default :players, :mission_mp_reward_day_id, from: nil, to: 0
	end
end
