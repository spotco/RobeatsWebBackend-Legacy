class CreateGearShopPurchases < ActiveRecord::Migration[5.1]
  def change
    create_table :gear_shop_purchases do |t|
      t.timestamps
    end
    add_column :gear_shop_purchases, :day, :integer
    add_column :gear_shop_purchases, :count, :integer
    add_column :gear_shop_purchases, :gear_shop_sale_id, :integer
    add_column :gear_shop_purchases, :player_id, :integer
  end
end
