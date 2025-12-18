class CreateMaterialDatabases < ActiveRecord::Migration[5.1]
  def change
    create_table :material_databases do |t|
      t.timestamps
    end
    add_column :material_databases, :material_id, :integer
    add_index :material_databases, :material_id, unique: true
    add_column :material_databases, :name, :string, :default => "?"
    add_column :material_databases, :tier, :integer, :default => 1

    create_table :player_owned_materials do |t|
      t.timestamps
    end
    add_column :player_owned_materials, :count, :integer, :default => 0
    add_reference :player_owned_materials, :material_database, foreign_key: true
		add_reference :player_owned_materials, :player, foreign_key: true
  end
end
