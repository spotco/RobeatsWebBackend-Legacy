class AddMarketplaceSale < ActiveRecord::Migration[5.1]
	def change
		create_table :marketplace_sales do |t|
			t.timestamps
		end
		add_reference :marketplace_sales, :player, foreign_key: true
		add_reference :marketplace_sales, :material_database, foreign_key: true
		add_column :marketplace_sales, :index, :integer, :default => 0
		add_column :marketplace_sales, :count, :integer, :default => 0
		add_column :marketplace_sales, :start_date, :integer, :default => 0
		add_column :marketplace_sales, :price, :integer, :default => 0
		add_column :marketplace_sales, :purchased, :bool, :default => false
		add_column :marketplace_sales, :purchased_by, :string, :default => ""
		
		change_column_null :marketplace_sales, :player_id, false
		change_column_null :marketplace_sales, :material_database_id, false
		change_column_null :marketplace_sales, :index, false
		change_column_null :marketplace_sales, :count, false
		change_column_null :marketplace_sales, :start_date, false
		change_column_null :marketplace_sales, :price, false
		change_column_null :marketplace_sales, :purchased, false
		change_column_null :marketplace_sales, :purchased_by, false
		
		add_index :marketplace_sales, [:player_id,:index], unique: true, :name => "i_marketplace_sale_player_index"
	end
end
