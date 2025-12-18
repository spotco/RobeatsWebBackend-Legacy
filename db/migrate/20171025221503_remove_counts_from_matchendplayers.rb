class RemoveCountsFromMatchendplayers < ActiveRecord::Migration[5.1]
  def change
		remove_column :match_end_evt_players, :perfect_count, :float
		remove_column :match_end_evt_players, :great_count, :float
		remove_column :match_end_evt_players, :okay_count, :float
		remove_column :match_end_evt_players, :miss_count, :float
		remove_column :match_end_evt_players, :rank, :float
		
		remove_column :match_start_evts, :start_time, :datetime
		
		add_column :match_end_evt_players, :accuracy, :float
  end
end
