class AddPerfecttimeToMatchEndEvtPlayer < ActiveRecord::Migration[5.1]
  def change
    add_column :match_end_evt_players, :perfect_time, :integer, :default => 0
    add_column :match_end_evt_players, :avg_ms_delta, :float, :default => 0
		add_column :match_end_evt_players, :avg_ms_delta_ct, :integer, :default => 0
  end
end
