class AddChallengepassv2ToPlayer < ActiveRecord::Migration[5.1]
	def change
		# "CPV2Points": 0,
		# "CPV2MonthID": 0,
		# "CPV2MonthUpgradeToVIP": false,
		# "CPV2DayID": 0,
		# "CPV2DayFlags": 0,
		# "CPV2WeekID": 0,
		# "CPV2WeekFlags": 0,
		# "CPV2StandardClaimedTier": 0,
		# "CPV2VIPClaimedTier": 0,
		change_table :players, :bulk => true do |t|
			t.integer :cpv2_points
			t.integer :cpv2_month_id
			t.boolean :cpv2_month_upgrade_to_vip
			t.integer :cpv2_day_id
			t.integer :cpv2_day_flags
			t.integer :cpv2_week_id
			t.integer :cpv2_week_flags
			t.integer :cpv2_standard_claimed_tier
			t.integer :cpv2_vip_claimed_tier
		end
		change_column_default :players, :cpv2_points, from: nil, to: 0
		change_column_default :players, :cpv2_month_id, from: nil, to: 0
		change_column_default :players, :cpv2_month_upgrade_to_vip, from: nil, to: false
		change_column_default :players, :cpv2_day_id, from: nil, to: 0
		change_column_default :players, :cpv2_day_flags, from: nil, to: 0
		change_column_default :players, :cpv2_week_id, from: nil, to: 0
		change_column_default :players, :cpv2_week_flags, from: nil, to: 0
		change_column_default :players, :cpv2_standard_claimed_tier, from: nil, to: 0
		change_column_default :players, :cpv2_vip_claimed_tier, from: nil, to: 0
	end
end
