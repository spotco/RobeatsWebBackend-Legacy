class AddCraftableEquipmentdbTypeMaterialdb < ActiveRecord::Migration[5.1]
  def change
		add_column :equipment_databases, :craftable, :boolean, :default => false
		add_column :material_databases, :material_type, :integer, :default => 1
		add_reference :gear_shop_sales, :material_database, foreign_key: true
  end
end
