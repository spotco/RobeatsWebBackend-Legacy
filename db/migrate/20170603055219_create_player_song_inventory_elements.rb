class CreatePlayerSongInventoryElements < ActiveRecord::Migration[5.1]
  def change
    create_table :player_song_inventory_elements do |t|

      t.timestamps
    end
  end
end
