class AddLoginRewardsToPlayer < ActiveRecord::Migration[5.1]
  def change
	change_table :players, :bulk => true do |t|
		t.integer :login_day_count
		t.integer :login_day_id
		t.integer :login_month_id
	end
	change_column_default :players, :login_day_count, from: nil, to: 0
	change_column_default :players, :login_day_id, from: nil, to: 0
	change_column_default :players, :login_month_id, from: nil, to: 0
  end
end
