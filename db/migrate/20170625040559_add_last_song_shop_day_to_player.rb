class AddLastSongShopDayToPlayer < ActiveRecord::Migration[5.1]
  def change
    add_column :players, :last_song_shop_day, :integer, :default => 0
  end
end
