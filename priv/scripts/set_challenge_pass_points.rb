tar_player = Player.where(:rbxname => "spotco").first;
tar_player.challenge_pass_points = 0;
tar_player.challenge_pass_active_tier = 0;
tar_player.challenge_pass_month_activated = false;
tar_player.vip_day = 0;
tar_player.save();
redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(tar_player.rbxid,get_day_id()))