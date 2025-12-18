class AddDayToDailyMissionProgress < ActiveRecord::Migration[5.1]
  def change
		add_column :daily_mission_progresses, :day, :integer
  end
end
