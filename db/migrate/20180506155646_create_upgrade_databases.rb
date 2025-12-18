class CreateUpgradeDatabases < ActiveRecord::Migration[5.1]
  def change
    create_table :upgrade_databases do |t|
      t.timestamps
    end
    add_column :upgrade_databases, :upgrade_id, :integer
    add_index :upgrade_databases, :upgrade_id, unique: true
    add_column :upgrade_databases, :name, :string, :default => ""
    
    create_table :player_equipment_inventory_element_upgrades do |t|
      t.timestamps
    end
    add_column :player_equipment_inventory_element_upgrades, :index, :integer
    add_reference :player_equipment_inventory_element_upgrades, :upgrade_database, foreign_key: true, index: { name: 'index_player_equipment_upgrade_id' }
    add_reference :player_equipment_inventory_element_upgrades, :player_equipment_inventory_element, foreign_key: true, index: { name: 'index_player_equipment_upgrades_element_id' }
    add_index :player_equipment_inventory_element_upgrades, [:player_equipment_inventory_element_id, :index], unique: true, :name => 'index_player_equipment_upgrades_element_id_index'
  end
end
