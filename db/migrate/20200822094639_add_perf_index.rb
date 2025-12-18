class AddPerfIndex < ActiveRecord::Migration[5.1]
	def change
		add_index :player_equipment_inventory_elements, [:player_id, :ownedid], unique: true, :name => "equipment_player_ownedid_index"
		add_index :player_equipped_elements, [:player_id, :player_equipment_inventory_element_id], unique: true, :name => "equipped_player_inventory_index"
		add_index :player_equipped_elements, [:player_id], :name => "equipped_player_index"
		add_index :player_equipped_elements, [:player_equipment_inventory_element_id], unique: true, :name => "equipped_inventory_index"
		add_index :gear_shop_purchases, [:player_id, :day], :name => "gear_shop_purchases_player_day_index"
		add_index :gear_shop_purchases, [:player_id, :gear_shop_sale_id], unique: true, :name => "gear_shop_purchases_player_saleid_index"
	end
end
