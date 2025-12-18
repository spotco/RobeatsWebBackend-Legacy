class CreatePlayerEquipmentInventoryElements < ActiveRecord::Migration[5.1]
  def change
    create_table :player_equipment_inventory_elements do |t|
      t.timestamps
    end
    add_column :player_equipment_inventory_elements, :ownedid, :integer
    add_column :player_equipment_inventory_elements, :player_id, :integer
    add_column :player_equipment_inventory_elements, :equipment_database_id, :integer
  end
end
