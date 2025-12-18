#reset to default
names = [
    "robeats_dev3"
];
names.each { |name|
    Player.where(:rbxname => name).each { |tar_player|
        tar_player.cpv2_points = 0
        tar_player.cpv2_month_id = 0
        tar_player.cpv2_month_upgrade_to_vip = false
        tar_player.cpv2_day_id = 0
        tar_player.cpv2_day_flags = 0
        tar_player.cpv2_week_id = 0
        tar_player.cpv2_week_flags = 0
        tar_player.cpv2_standard_claimed_tier = 0
        tar_player.cpv2_vip_claimed_tier = 0
        
        tar_player.save()
        redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(tar_player.rbxid,get_day_id()))
    }
};
nil

#set cpv2 values
names = [
    "robeats_dev3"
];
names.each { |name|
    Player.where(:rbxname => name).each { |tar_player|
        tar_player.cpv2_points = 150
        tar_player.cpv2_month_id = get_month()
        tar_player.cpv2_day_id = get_day_id()
        tar_player.cpv2_week_id = get_week()
        
        tar_player.save()
        redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(tar_player.rbxid,get_day_id()))
    }
};
nil