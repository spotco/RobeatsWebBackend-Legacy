class AddChallengepassToPlayer < ActiveRecord::Migration[5.1]
	def change
		add_column :players, :challenge_pass_points, :int, :default => 0
		add_column :players, :challenge_pass_month, :int, :default => 0
		add_column :players, :challenge_pass_month_activated, :bool, :default => false
		add_column :players, :challenge_pass_active_tier, :int, :default => 0
	end
end
