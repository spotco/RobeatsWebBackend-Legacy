#DEPRECATED - not used
class MatchStartEvtPlayer < ApplicationRecord
  # :connection_success

  belongs_to :match_start_evt, :counter_cache => true
  belongs_to :player
  belongs_to :song_database
end
