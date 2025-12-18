class AddSongInventoryUniqueIndex < ActiveRecord::Migration[5.1]
  def change
		add_index :player_song_inventory_elements, [:player_id, :song_database_id], unique: true, :name => 'index_song_inventory_on_player_id_and_song_database_id'
  end
end
