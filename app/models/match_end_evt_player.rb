class MatchEndEvtPlayer < ApplicationRecord
  # :score
  # :naked_score
	# :accuracy
	
	def gear_mult
		return naked_score
	end
	
  belongs_to :player
  belongs_to :match_end_evt, :counter_cache => true
  belongs_to :song_database
end
