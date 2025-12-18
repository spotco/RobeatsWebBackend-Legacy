class AddTeamContrCapToPlayer < ActiveRecord::Migration[5.1]
	def change
		change_table :players, :bulk => true do |t|
			t.integer :team_contribution_cap_daily_song_mission
			t.integer :team_contribution_cap_daily_song_mission_dayid
		end
		change_column_default :players, :team_contribution_cap_daily_song_mission, from: nil, to: 0
		change_column_default :players, :team_contribution_cap_daily_song_mission_dayid, from: nil, to: 0
	end
end
