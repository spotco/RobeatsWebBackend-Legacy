class CreateDailyMissions < ActiveRecord::Migration[5.1]
  def change
		create_table :daily_missions do |t|
			t.timestamps
		end
		add_column :daily_missions, :mission_id, :integer
		add_column :daily_missions, :day, :integer
		add_column :daily_missions, :mission_type, :integer
		add_column :daily_missions, :difficulty, :integer
		add_reference :daily_missions, :song_database, foreign_key: true
		add_column :daily_missions, :count, :integer
		add_column :daily_missions, :players_required, :integer
		add_column :daily_missions, :reward_type, :integer
		add_column :daily_missions, :reward_amount, :integer
  end
end
