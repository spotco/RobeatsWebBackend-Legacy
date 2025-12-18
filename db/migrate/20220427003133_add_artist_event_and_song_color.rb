class AddArtistEventAndSongColor < ActiveRecord::Migration[5.1]
	def change
		add_column :song_databases, :is_remix, :boolean, :default => false
		add_column :song_databases, :color1, :integer, :default => -1
		add_column :song_databases, :color2, :integer, :default => -1
		
		create_table :artist_events do |t|
			t.timestamps
		end
		add_column :artist_events, :event_id, :integer, :default => 0
		add_index :artist_events, [:event_id], unique: true
		add_column :artist_events, :name, :string, :default => ""
		
		create_table :artist_event_songs do |t|
			t.timestamps
		end
		add_reference :artist_event_songs, :song_database, foreign_key: true
		add_reference :artist_event_songs, :artist_event, foreign_key: true
		add_index :artist_event_songs, [:song_database_id,:artist_event_id], unique: true, name: 'artist_event_songs_song_database_artist_event'
	end
end
