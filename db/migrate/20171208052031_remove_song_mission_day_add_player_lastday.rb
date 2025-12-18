class RemoveSongMissionDayAddPlayerLastday < ActiveRecord::Migration[5.1]
  def change
		remove_column :players, :last_song_shop_day, :integer
		remove_column :players, :last_mission_day, :integer
		add_column :players, :last_updated_day, :integer, :default => 0
  end
end
