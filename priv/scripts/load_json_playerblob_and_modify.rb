playerblob = Playerblob.create_from_json_str(File.open("./priv/scripts/playerblobs/tishcat_3_13_2023.json").read)

ownedid_to_owned_equipment = {}
max_ownedid = 1

for owned_equipment in playerblob.OwnedEquipment
	ownedid_to_owned_equipment[owned_equipment[:OwnedID]] = owned_equipment
	if owned_equipment[:OwnedID] > max_ownedid then
		max_ownedid = owned_equipment[:OwnedID]
	end
end

while playerblob.OwnedEquipment.count < 100 do
	max_ownedid += 1
	random_owned_equipment = ownedid_to_owned_equipment.values.sample
	new_owned_equipment = random_owned_equipment.clone
	new_owned_equipment[:OwnedID] = max_ownedid
	#insert new_owned_equipment into playerblob.OwnedEquipment
	playerblob.OwnedEquipment << new_owned_equipment
end

puts playerblob.to_json