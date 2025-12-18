class AddSaleInfo < ActiveRecord::Migration[5.1]
  def change
		create_table :sale_song_packs do |t|
			t.timestamps
		end
		add_column :sale_song_packs, :name, :string, :default => ""
		add_column :sale_song_packs, :cover_img, :string, :default => ""
		add_column :sale_song_packs, :description, :string, :default => ""
		add_column :sale_song_packs, :sale_id, :int, :default => -1
		add_column :sale_song_packs, :limited, :bool, :default => false
		add_index :sale_song_packs, [:sale_id], unique: true, :name => "i_sale_song_pack"
		
		create_table :sale_song_pack_items do |t|
			t.timestamps
		end
		add_reference :sale_song_pack_items, :sale_song_pack, foreign_key: true
		add_reference :sale_song_pack_items, :song_database, foreign_key: true
		add_index :sale_song_pack_items, [:sale_song_pack_id, :song_database_id], unique: true, :name => "i_song_shop_sales_item_unique"
  end
end
