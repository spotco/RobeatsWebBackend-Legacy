class CreateEquipmentDatabases < ActiveRecord::Migration[5.1]  
  def change
    create_table :equipment_databases do |t|
      t.timestamps
    end
    add_column :equipment_databases, :equipmentid, :integer
    add_column :equipment_databases, :name, :string
    add_column :equipment_databases, :slot, :integer
    add_column :equipment_databases, :gearpower, :integer
    add_column :equipment_databases, :tier, :integer
    
    add_index :equipment_databases, :equipmentid, unique: true
  end
end
