=begin
load './priv/scripts/load_playerblob.rb'
Playerblob.create_from_stored_for_rbxid_dayid(Player.where(:rbxname => "spotco").first.rbxid, get_day_id()).to_json
=end
playerblob_str = File.open("./priv/scripts/playerblobs/test_owned_100_gear.json").read

tar_player = Player.where(:rbxname => "spotco").first;
rbxid = tar_player.rbxid;
dayid = get_day_id();

param_playerblob = Playerblob.create_from_json_str(playerblob_str);
param_playerblob.UserId = rbxid;
param_playerblob.DayMissionProgress.clear
param_playerblob.WeekMissionProgress.clear
param_playerblob.SongShopDayInfo.clear
param_playerblob.GearShopDayInfo.clear
param_playerblob.Equipped.clear
param_playerblob.Loadouts.clear
param_playerblob.DanceEquipped.clear
param_playerblob.EquippedPets.clear
stored_playerblob = Playerblob.create_from_stored_for_rbxid_dayid(rbxid, dayid);

@DEFAULT_PLAYERBLOB = Playerblob.new;

param_playerblob.validate();
stored_playerblob.validate();

changelist = stored_playerblob.get_changelist_to_playerblob(param_playerblob);
stored_playerblob.apply_changelist_for_day(changelist, dayid);
Playerblob.__store_to_redis_for_rbxid_dayid(stored_playerblob.UserId, dayid, stored_playerblob);

def get_playerblob_from_database_only(rbxid,dayid)
    rtv = Playerblob.new
    tar_player = Player.get_create_player(rbxid)
    rtv.LastModifiedTime = tar_player.last_modified
    Playerblob.INSTANCE_VAR_TO_PLAYERMODEL_VAR().each { |instance_var, model_var|
        val = tar_player.send(model_var)
        if val.nil? then
            val = @DEFAULT_PLAYERBLOB.send(instance_var)
        end
        rtv.send_write(instance_var, val)
    }
    Playerblob.INSTANCE_VAR_TO_MODEL_TYPE().each { |instance_var, model_class|
        model_class.create_playerblob_from_database(rtv, tar_player, rbxid, dayid)
    }
    return rtv
end;

stored_playerblob = get_playerblob_from_database_only(rbxid, dayid);

param_playerblob = Playerblob.create_from_json_str(playerblob_str);
param_playerblob.UserId = rbxid;
param_playerblob.DayMissionProgress.clear
param_playerblob.WeekMissionProgress.clear
param_playerblob.SongShopDayInfo.clear
param_playerblob.GearShopDayInfo.clear

changelist_post = stored_playerblob.get_changelist_to_playerblob(param_playerblob);
stored_playerblob.apply_changelist_for_day(changelist_post, dayid);
Playerblob.__store_to_redis_for_rbxid_dayid(stored_playerblob.UserId, dayid, stored_playerblob);
nil