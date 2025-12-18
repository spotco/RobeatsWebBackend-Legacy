class AddPetToPlayer < ActiveRecord::Migration[5.1]
	def change
		create_table :pet_databases do |t|
			t.timestamps
		end
		add_column :pet_databases, :pet_id, :integer, :default => 0
		add_column :pet_databases, :name, :string, :default => ""
		add_reference :pet_databases, :material_database, foreign_key: true
		add_column :pet_databases, :rarity, :integer, :default => 0
		add_index :pet_databases, [:pet_id], unique: true
		
		create_table :player_owned_pets do |t|
			t.timestamps
		end
		add_reference :player_owned_pets, :player, foreign_key: true
		add_reference :player_owned_pets, :pet_database, foreign_key: true
		add_column :player_owned_pets, :ownedid, :integer, :default => 0
		add_column :player_owned_pets, :exp, :integer, :default => 0
		add_column :player_owned_pets, :rank, :integer, :default => 1
		add_column :player_owned_pets, :tradeable, :boolean, :default => true
		
		add_index :player_owned_pets, [:player_id,:ownedid], unique: true
		
		create_table :player_equipped_pets do |t|
			t.timestamps
		end
		add_reference :player_equipped_pets, :player, foreign_key: true
		add_reference :player_equipped_pets, :player_owned_pet, foreign_key: true
		add_column :player_equipped_pets, :slot, :integer, :default => 0
		
		add_index :player_equipped_pets, [:player_id,:slot], unique: true
		add_index :player_equipped_pets, [:player_id,:player_owned_pet_id], unique: true
		
		add_reference :player_loadouts, :player_owned_pet, foreign_key: true
		add_column :player_loadouts, :pet_slot, :integer
		change_column_default :player_loadouts, :pet_slot, from: nil, to: -1
	end
end
