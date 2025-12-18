class AddTeamContributionFields < ActiveRecord::Migration[5.1]
	def change
		# batch change table, don't set default in the creation statement (very slow)
		# set default afterwards, then run batch_write_to_players after migrated
		change_table :players, :bulk => true do |t|
			t.integer :team_buff_weekid
			t.integer :team_buff_color
			t.integer :team_buff_level
		end
		change_column_default :players, :team_buff_weekid, from: nil, to: 0
		change_column_default :players, :team_buff_color, from: nil, to: 0
		change_column_default :players, :team_buff_level, from: nil, to: 0
	
		add_column :guilds, :star_currency, :integer, :default => 0
		
		add_column :player_guild_memberships, :joined_weekid, :integer, :default => 0
		
		create_table :guild_week_contribution_entries do |t|
			t.timestamps
		end
		add_reference :guild_week_contribution_entries, :guild, foreign_key: true
		add_column :guild_week_contribution_entries, :week_id, :integer, :default => 0
		add_column :guild_week_contribution_entries, :selected_color, :integer, :default => 0
		add_column :guild_week_contribution_entries, :contribution_points_total, :integer, :default => 0
		add_index :guild_week_contribution_entries, [:week_id], using: :btree #for SELECT COUNT(*) index-only scan
		add_index :guild_week_contribution_entries, [:week_id, :contribution_points_total], order: {contribution_points_total: :desc}, :name => "guild_week"
		add_index :guild_week_contribution_entries, [:guild_id,:week_id], unique: true, :name => "guild_week_contribution_unique"
		
		create_table :player_guild_membership_contributions do |t|
			t.timestamps
		end
		add_reference :player_guild_membership_contributions, :player_guild_membership, foreign_key: true, index: { name: 'index_guild_membership_contribution_to_membership' }
		add_column :player_guild_membership_contributions, :week_id, :integer, :default => 0
		add_column :player_guild_membership_contributions, :contribution_points, :integer, :default => 0
		add_index :player_guild_membership_contributions, [:player_guild_membership_id,:week_id], unique: true, :name => "player_guild_membership_week_unique"
	end
end
