class ArtistEventSong < ApplicationRecord
	# add_reference :artist_event_song, :song_database, foreign_key: true
	# add_reference :artist_event_song, :artist_event, foreign_key: true
	# add_index :artist_event_song, [:song_database_id,:artist_event_id], unique: true
	
	belongs_to :artist_event
	belongs_to :song_database
end