class CreateSongShopPurchases < ActiveRecord::Migration[5.1]
  def change
    create_table :song_shop_purchases do |t|
      t.integer :day
      t.integer :count

      t.timestamps
    end

    add_reference :song_shop_purchases, :song_shop_sale, foreign_key: true
    add_reference :song_shop_purchases, :player, foreign_key: true

  end
end
