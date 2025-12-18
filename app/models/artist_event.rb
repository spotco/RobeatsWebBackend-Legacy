class ArtistEvent < ApplicationRecord
	# add_column :artist_events, :event_id, :integer, :default => 0
	# add_index :artist_events, [:event_id], unique: true
	# add_column :artist_events, :name, :string, :default => ""
	
	has_many :artist_event_songs
end