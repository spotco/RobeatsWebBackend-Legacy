tar_player = Player.where(:rbxid => 103972519).first;
tar_pet_database = PetDatabase.where(:pet_id => 32).first;
tar_player_owned_pet = PlayerOwnedPet.where(:player_id => tar_player.id, :pet_database_id => tar_pet_database.id).first;

tar_player_owned_pet.rank = 4
tar_player_owned_pet.exp = 662450
tar_player_owned_pet.save!

redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(tar_player.rbxid,get_day_id()))
redis_del(PlayerOwnedPet.cache_partial_key_for_rbxid(tar_player.rbxid))