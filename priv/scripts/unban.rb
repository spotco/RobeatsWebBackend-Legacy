tar_player = Player.where(:rbxid => 180964481).first;
tar_player.banned = false;
tar_player.warning = "You have been permanently banned for exploiting in Robeats.";
tar_player.save();
redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(tar_player.rbxid,get_day_id()))