tar_player = Player.where(:rbxname => "Nurexo").first;
tar_player.star_currency = tar_player.star_currency + 30
tar_player.save()
redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(tar_player.rbxid,get_day_id()))