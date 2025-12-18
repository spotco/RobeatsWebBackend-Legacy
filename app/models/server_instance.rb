class ServerInstance < ApplicationRecord
  # :start_time,
  # :end_time,
  # :spid

  has_many :match_start_evts
  has_many :match_end_evts
  has_many :report_events

end
