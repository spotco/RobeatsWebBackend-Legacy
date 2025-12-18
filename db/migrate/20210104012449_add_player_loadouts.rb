class AddPlayerLoadouts < ActiveRecord::Migration[5.1]
  def change
		create_table :player_loadouts do |t|
      t.timestamps
    end
		add_reference :player_loadouts, :player, foreign_key: true
		add_reference :player_loadouts, :player_equipment_inventory_element, foreign_key: true
		add_column :player_loadouts, :loadout_id, :integer, default: 0
		add_column :player_loadouts, :loadout_index, :integer, default: 1
		add_column :player_loadouts, :visible, :boolean, default: true
		add_index :player_loadouts, [:player_id], :name => "loadout_player_id"
		add_index :player_loadouts, [:player_id, :loadout_id], unique: true, :name => "loadout_player_id_loadout_id"
  end
end
