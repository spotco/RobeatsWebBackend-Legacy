class AddLastmissiondayMissionrankToPlayer < ActiveRecord::Migration[5.1]
  def change
		add_column :players, :last_mission_day, :integer, :default => 0
		add_column :players, :mission_rank, :integer, :default => 0
  end
end
