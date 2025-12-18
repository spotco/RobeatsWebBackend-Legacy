class CreateCollectionLeaderboard < ActiveRecord::Migration[5.1]
	def change
		create_table :player_collection_leaderboard_entries do |t|
			t.timestamps
		end
		
		add_column :player_collection_leaderboard_entries, :category, :integer, :default => 0
		add_column :player_collection_leaderboard_entries, :value, :integer, :default => 0
		add_reference :player_collection_leaderboard_entries, :player, foreign_key: true
		
		add_index :player_collection_leaderboard_entries, [:player_id, :category], unique: true, name: "collection_leaderboard_entry_category_to_player"
	end
end
