class CreateDailyMissionProgresses < ActiveRecord::Migration[5.1]
  def change
    create_table :daily_mission_progresses do |t|
      t.timestamps
    end
		add_column :daily_mission_progresses, :count, :integer
		add_column :daily_mission_progresses, :completed, :boolean
		add_reference :daily_mission_progresses, :daily_mission, foreign_key: true
		add_reference :daily_mission_progresses, :player, foreign_key: true
  end
end
