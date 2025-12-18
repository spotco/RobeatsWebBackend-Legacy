class AddLoadoutSlotIncreaseLevelToPlayer < ActiveRecord::Migration[5.1]
  def change
		change_table :players, :bulk => true do |t|
			t.integer :loadout_slot_increase_level
		end
		change_column_default :players, :loadout_slot_increase_level, from: nil, to: 0
  end
end
