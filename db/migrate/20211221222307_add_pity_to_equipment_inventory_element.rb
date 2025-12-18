class AddPityToEquipmentInventoryElement < ActiveRecord::Migration[5.1]
  def change
		change_table :player_equipment_inventory_elements, :bulk => true do |t|
			t.integer :boost_used_count
			t.integer :boost_used_id
		end
		change_column_default :player_equipment_inventory_elements, :boost_used_count, from: nil, to: 0
		change_column_default :player_equipment_inventory_elements, :boost_used_id, from: nil, to: 0
  end
end
