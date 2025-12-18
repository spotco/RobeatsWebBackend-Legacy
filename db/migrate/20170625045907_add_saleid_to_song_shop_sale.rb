class AddSaleidToSongShopSale < ActiveRecord::Migration[5.1]
  def change
    add_column :song_shop_sales, :sale_id, :integer, :default => 0
  end
end
