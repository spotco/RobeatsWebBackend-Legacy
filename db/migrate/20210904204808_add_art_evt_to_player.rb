class AddArtEvtToPlayer < ActiveRecord::Migration[5.1]
	def change
		change_table :players, :bulk => true do |t|
			t.integer :art_evt_id
			t.integer :art_evt_points
			t.integer :art_evt_claimed
		end
		change_column_default :players, :art_evt_id, from: nil, to: 0
		change_column_default :players, :art_evt_points, from: nil, to: 0
		change_column_default :players, :art_evt_claimed, from: nil, to: 0
		
		add_column :day_events, :param3, :integer, :default => 0
	end
end
