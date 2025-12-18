class AddPlayerSongStatsUniqueIndex < ActiveRecord::Migration[5.1]
  def change
		add_index :player_song_stats, [:player_id, :song_database_id], unique: true
  end
end
