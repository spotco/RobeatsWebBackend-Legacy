class AddMatchstartevtMatchstartevtplayerMatchendevtMatchendevtplayerProps < ActiveRecord::Migration[5.1]
  def change
    add_column :match_start_evts, :start_time, :timestamp
    add_column :match_start_evts, :connections_success, :integer
    add_column :match_start_evts, :connections_failure, :integer
    add_reference :match_start_evts, :song_database, foreign_key: true
    add_reference :match_start_evts, :server_instance, foreign_key: true

    add_column :match_start_evt_players, :connection_success, :boolean
    add_reference :match_start_evt_players, :song_database, foreign_key: true
    add_reference :match_start_evt_players, :match_start_evt, foreign_key: true
    add_reference :match_start_evt_players, :player, foreign_key: true

    add_column :match_end_evts, :completed_count, :integer
    add_reference :match_end_evts, :song_database, foreign_key: true
    add_reference :match_end_evts, :server_instance, foreign_key: true

    add_column :match_end_evt_players, :score, :integer
    add_column :match_end_evt_players, :rank, :integer
    add_reference :match_end_evt_players, :player, foreign_key: true
    add_reference :match_end_evt_players, :match_end_evt, foreign_key: true
    add_reference :match_end_evt_players, :song_database, foreign_key: true
  end
end
