class AddMatchLeavePenaltyV2 < ActiveRecord::Migration[5.1]
  def change
		add_column :players, :just_left_match, :boolean, :default => false
		add_column :players, :match_leave_penalty_end_time, :integer, :default => 0
  end
end
