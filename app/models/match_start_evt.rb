class MatchStartEvt < ApplicationRecord
  # :connections_success,
  # :connections_failure

  belongs_to :song_database
  belongs_to :server_instance

  has_many :match_start_evt_players, dependent: :destroy
end
