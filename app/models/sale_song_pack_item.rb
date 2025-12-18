class SaleSongPackItem < ApplicationRecord	
	# add_reference :sale_song_pack_items, :sale_song_pack, foreign_key: true
	# add_reference :sale_song_pack_items, :song_database, foreign_key: true
	# add_index :sale_song_pack_items, [:sale_song_pack_id, :song_database_id], unique: true, :name => "i_song_shop_sales_item_unique"
	
	belongs_to :sale_song_pack
	belongs_to :song_database
end
