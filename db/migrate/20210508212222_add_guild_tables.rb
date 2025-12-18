class AddGuildTables < ActiveRecord::Migration[5.1]
	def change
		create_table :guilds do |t|
			t.timestamps
		end
		add_column :guilds, :name, :string, :default => ""
		add_column :guilds, :icon, :string, :default => ""
		add_column :guilds, :message, :string, :default => ""
		add_index :guilds, [:name], :name => "guild_name"
		
		create_table :player_guild_memberships do |t|
			t.timestamps
		end
		add_column :player_guild_memberships, :rank, :integer, :default => 0
		add_column :player_guild_memberships, :contribution_points, :integer, :default => 0
		add_column :player_guild_memberships, :contribution_point_month_id, :integer, :default => 0
		add_reference :player_guild_memberships, :player, foreign_key: true
		add_reference :player_guild_memberships, :guild, foreign_key: true
		add_index :player_guild_memberships, [:player_id], unique: true, :name => "guild_membership_player_id"
		add_index :player_guild_memberships, [:guild_id], :name => "guild_membership_guild_id"
	end
end
