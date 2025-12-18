tar_player = Player.where(:rbxname => "spotco").first;
tar_player.vip_day = get_day_id() + 30
tar_player.save()
redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(tar_player.rbxid,get_day_id()))