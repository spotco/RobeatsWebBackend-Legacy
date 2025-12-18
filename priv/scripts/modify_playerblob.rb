rbxid = Player.where(:rbxname => "spotco").first.rbxid;
dayid = get_day_id();

param_playerblob = Playerblob.create_from_stored_for_rbxid_dayid(rbxid, dayid);

##### MODIFY PLAYERBLOB

param_playerblob.OwnedPets << {
    :OwnedID => 1,
    :PetID => 1,
    :Exp => 0,
    :Rank => 1,
    :Tradeable => true
}

##### END MODIFY

param_playerblob.validate();

stored_playerblob = Playerblob.create_from_stored_for_rbxid_dayid(rbxid, dayid);
stored_playerblob.validate();

changelist = stored_playerblob.get_changelist_to_playerblob(param_playerblob);

puts "---CHANGELIST---";
puts changelist.to_json;
puts "---END CHANGELIST---";

if changelist.length > 0 then
    stored_playerblob.apply_changelist_for_day(changelist, dayid);
    Playerblob.__store_to_redis_for_rbxid_dayid(stored_playerblob.UserId, dayid, stored_playerblob);
    puts "--CHANGELIST APPLIED!--";
else
    throw "changelist length 0";
end
nil