class AddDanceidToWebnpc < ActiveRecord::Migration[5.1]
	def change
		change_table :web_npcs, :bulk => true do |t|
			t.integer :dance_id
		end
		change_column_default :web_npcs, :dance_id, from: nil, to: -1
	end
end
