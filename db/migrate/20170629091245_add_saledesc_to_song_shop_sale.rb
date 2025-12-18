class AddSaledescToSongShopSale < ActiveRecord::Migration[5.1]
  def change
    add_column :song_shop_sales, :sale_description, :string
  end
end
