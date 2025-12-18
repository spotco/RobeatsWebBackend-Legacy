class AddOverrideAppearanceIdToEquipmentInventoryElement < ActiveRecord::Migration[5.1]
	def change
		change_table :player_equipment_inventory_elements, :bulk => true do |t|
			t.integer :override_appearance_id
		end
		change_column_default :player_equipment_inventory_elements, :override_appearance_id, from: nil, to: 0
  end
end
