class SetPlayerLoadoutsDefaultPetSlotTo1 < ActiveRecord::Migration[5.1]
  def change
	change_column_default :player_loadouts, :pet_slot, from: -1, to: 1
  end
end
