class AddCounterCaches < ActiveRecord::Migration[5.1]
  def change
    # MatchStartEvt.find_each { |match_start_evt| MatchStartEvt.reset_counters(match_start_evt.id, :match_start_evt_players) }
    # MatchEndEvt.find_each { |itr| MatchEndEvt.reset_counters(itr.id,:match_end_evt_players) }
    add_column :match_end_evts, :match_end_evt_players_count, :integer, :default => 0
    add_column :match_start_evts, :match_start_evt_players_count, :integer, :default => 0
  end
end
