class AddNoteCountsToMatchendevtplayer < ActiveRecord::Migration[5.1]
  def change
    add_column :match_end_evt_players, :perfect_count, :integer, :default => 0
    add_column :match_end_evt_players, :great_count, :integer, :default => 0
    add_column :match_end_evt_players, :okay_count, :integer, :default => 0
    add_column :match_end_evt_players, :miss_count, :integer, :default => 0
  end
end
