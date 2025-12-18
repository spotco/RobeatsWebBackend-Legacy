class CreateWeeklyMissions < ActiveRecord::Migration[5.1]
  def change
		create_table :weekly_missions do |t|
			t.timestamps
		end
		add_column :weekly_missions, :mission_id, :integer
		add_column :weekly_missions, :week_id, :integer
		add_column :weekly_missions, :mission_type, :integer
		add_column :weekly_missions, :difficulty, :integer
		add_reference :weekly_missions, :song_database, foreign_key: true
		add_column :weekly_missions, :count, :integer
		add_column :weekly_missions, :players_required, :integer
		add_column :weekly_missions, :reward_type, :integer
		add_column :weekly_missions, :reward_amount, :integer
    
    create_table :weekly_mission_progresses do |t|
      t.timestamps
    end
		add_column :weekly_mission_progresses, :count, :integer
		add_column :weekly_mission_progresses, :completed, :boolean
    add_column :weekly_mission_progresses, :week_id, :integer
		add_reference :weekly_mission_progresses, :weekly_mission, foreign_key: true
		add_reference :weekly_mission_progresses, :player, foreign_key: true
  end
end
