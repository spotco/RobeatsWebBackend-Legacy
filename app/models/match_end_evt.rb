class MatchEndEvt < ApplicationRecord
	# :num_leavers

  belongs_to :song_database

  has_many :match_end_evt_players, dependent: :destroy
end
