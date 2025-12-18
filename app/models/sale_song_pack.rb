class SaleSongPack < ApplicationRecord	
	# add_column :sale_song_packs, :name, :string, :default => ""
	# add_column :sale_song_packs, :cover_img, :string, :default => ""
	# add_column :sale_song_packs, :description, :string, :default => ""
	# add_column :sale_song_packs, :sale_id, :int, :default => -1
	# add_column :sale_song_packs, :limited, :bool, :default => false
	# add_index :sale_song_packs, [:sale_id], unique: true, :name => "i_sale_song_pack"
	
	has_many :sale_song_pack_items
end
