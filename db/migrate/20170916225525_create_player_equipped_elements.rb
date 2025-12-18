class CreatePlayerEquippedElements < ActiveRecord::Migration[5.1]
  def change
    create_table :player_equipped_elements do |t|
      t.timestamps
    end
    add_column :player_equipped_elements, :visible, :boolean
    add_column :player_equipped_elements, :player_id, :integer
    add_column :player_equipped_elements, :player_equipment_inventory_element_id, :integer
  end
end
