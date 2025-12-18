class CreateGearShopSales < ActiveRecord::Migration[5.1]
  def change
    create_table :gear_shop_sales do |t|
      t.timestamps
    end
    add_column :gear_shop_sales, :day, :integer
    add_column :gear_shop_sales, :price_type, :integer
    add_column :gear_shop_sales, :price_value, :integer
    add_column :gear_shop_sales, :sale_id, :integer
    add_column :gear_shop_sales, :equipment_database_id, :integer
  end
end
