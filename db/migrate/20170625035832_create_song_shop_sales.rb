class CreateSongShopSales < ActiveRecord::Migration[5.1]
  def change
    create_table :song_shop_sales do |t|
      t.integer :day
      t.integer :price_type
      t.integer :price_value
      t.integer :song_key

      t.timestamps
    end

    add_reference :song_shop_sales, :song_database, foreign_key: true
  end
end
