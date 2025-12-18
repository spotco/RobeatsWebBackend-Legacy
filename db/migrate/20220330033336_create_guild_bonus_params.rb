class CreateGuildBonusParams < ActiveRecord::Migration[5.1]
	def change
		add_column :players, :team_bonus_weekid, :integer
		add_column :players, :team_bonus_claimed, :integer
		change_column_default :players, :team_bonus_weekid, from: nil, to: 0
		change_column_default :players, :team_bonus_claimed, from: nil, to: 0
		
		add_column :guilds, :bonus_weekid, :integer, :default => 0
		add_column :guilds, :bonus_flag, :integer, :default => 0
	end
end
