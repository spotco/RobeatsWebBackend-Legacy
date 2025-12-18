class AddComboKeySaleImageToSongShopSale < ActiveRecord::Migration[5.1]
  def change
    add_column :song_shop_sales, :sale_combo_key, :integer
    add_column :song_shop_sales, :sale_image, :string
  end
end
