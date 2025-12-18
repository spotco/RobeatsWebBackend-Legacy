class AddVipToSongdatabase < ActiveRecord::Migration[5.1]
  def change
    add_column :song_databases, :vip, :boolean, :default => false
  end
end
