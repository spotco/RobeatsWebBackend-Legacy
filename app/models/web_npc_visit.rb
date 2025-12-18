class WebNpcVisit < ApplicationRecord
	
	# bool visited
	
	belongs_to :player
	belongs_to :web_npc
	
end
