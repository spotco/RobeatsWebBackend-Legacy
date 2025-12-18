class AddVipToPlayerblob < ActiveRecord::Migration[5.1]
  def change
    add_column :players, :vip_day, :int, :default => 0
  end
end
