class AddNumLeaversToMatchEndEvt < ActiveRecord::Migration[5.1]
  def change
		remove_column :match_end_evts, :completed_count, :integer
		add_column :match_end_evts, :num_leavers, :integer, :default => 0
  end
end
