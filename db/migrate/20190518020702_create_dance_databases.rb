class CreateDanceDatabases < ActiveRecord::Migration[5.1]
	def change
		create_table :dance_databases do |t|
			t.timestamps
		end
		add_column :dance_databases, :dance_id, :int, :default => 0
		add_column :dance_databases, :name, :string, :default => ""
		add_column :dance_databases, :default, :boolean, :default => false
		add_column :dance_databases, :rarity, :int, :default => 0
		add_index :dance_databases, [:dance_id], unique: true
		
		create_table :player_owned_dances do |t|
			t.timestamps
		end
		add_reference :player_owned_dances, :player, foreign_key: true
		add_reference :player_owned_dances, :dance_database, foreign_key: true
		add_index :player_owned_dances, [:player_id, :dance_database_id], unique: true
		
		create_table :player_equipped_dances do |t|
			t.timestamps
		end
		add_reference :player_equipped_dances, :player, foreign_key: true
		add_reference :player_equipped_dances, :dance_database, foreign_key: true
		add_index :player_equipped_dances, [:player_id, :dance_database_id], unique: true
		
    create_table :dance_shop_sales do |t|
      t.timestamps
    end
    add_column :dance_shop_sales, :day, :integer
    add_column :dance_shop_sales, :price_type, :integer
    add_column :dance_shop_sales, :price_value, :integer
    add_column :dance_shop_sales, :sale_id, :integer
    add_reference :dance_shop_sales, :dance_database, foreign_key: true
	end
end
