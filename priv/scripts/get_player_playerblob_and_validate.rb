player = Player.where(:rbxid => 103972519).first;
@dayid = get_day_id();
@rbxid = player.rbxid;
@DEFAULT_PLAYERBLOB = Playerblob.new;

Playerblob.create_from_stored_for_rbxid_dayid(@rbxid, @dayid);

playerblob_redis = Playerblob.__create_from_redis_for_rbxid_dayid(@rbxid, @dayid);

def get_playerblob_from_database_only
    rtv = Playerblob.new
    tar_player = Player.get_create_player(@rbxid)
    rtv.LastModifiedTime = tar_player.last_modified
    Playerblob.INSTANCE_VAR_TO_PLAYERMODEL_VAR().each { |instance_var, model_var|
        val = tar_player.send(model_var)
        if val.nil? then
            val = @DEFAULT_PLAYERBLOB.send(instance_var)
        end
        rtv.send_write(instance_var, val)
    }
    Playerblob.INSTANCE_VAR_TO_MODEL_TYPE().each { |instance_var, model_class|
        model_class.create_playerblob_from_database(rtv, tar_player, @rbxid, @dayid)
    }
    return rtv
end;
playerblob_database = get_playerblob_from_database_only();

def get_playerblob_from_partials
    rtv = Playerblob.new
    tar_player = Player.get_create_player(@rbxid)
    rtv.LastModifiedTime = tar_player.last_modified
    Playerblob.INSTANCE_VAR_TO_PLAYERMODEL_VAR().each { |instance_var, model_var|
        val = tar_player.send(model_var)
        if val.nil? then
            val = @DEFAULT_PLAYERBLOB.send(instance_var)
        end
        rtv.send_write(instance_var, val)
    }
    Playerblob.INSTANCE_VAR_TO_MODEL_TYPE().each { |instance_var, model_class|
        partial = model_class.get_partial_for_rbxid(@rbxid)
        if partial.nil? then
            model_class.create_playerblob_from_database(rtv, tar_player, @rbxid, @dayid)
        else
            rtv.send_write(instance_var, partial)
        end
    }
    return rtv
end;
playerblob_partial = get_playerblob_from_partials();

hash_redis = JSON.parse(playerblob_redis.to_json, {:symbolize_names => true});
hash_database = JSON.parse(playerblob_database.to_json, {:symbolize_names => true});
hash_partial = JSON.parse(playerblob_partial.to_json, {:symbolize_names => true});

def debug_mismatch_hash(hash_a, hash_b, msg)
   (1..hash_a.length).each { |i|
       if hash_a[i] != hash_b[i] then
        puts "--mismatch(%s)--\n**a[%d] (%s)\n\n**b[%d] (%s)" % [
            msg,
            i,
            hash_a[i],
            i,
            hash_b[i]
        ]
        if hash_a[i].class == Array and hash_b[i].class == Array then
            if hash_a[i].length != hash_b[i].length then
                puts "hash_a[i].length(%d) hash_b[i].length(%d)" % [hash_a[i].length, hash_b[i].length]
            else
                (1..hash_a[i].length).each { |j|
                    if hash_a[i][j] != hash_b[i][j] then
                       puts "hash_a[i][%d](%s) != hash_b[i][%d](%s)" % [
                           j,
                           hash_a[i][j],
                           j,
                           hash_b[i][j]
                       ] 
                    end
                }
            end
        else
            puts "(simple value)"
        end
        throw "HASH MISMATCH"
       end
   } 
end;
if hash_database != hash_redis then
   debug_mismatch_hash(hash_database, hash_redis, "hash_database<>hash_redis");
end;
if hash_database != hash_partial then
   debug_mismatch_hash(hash_database, hash_partial, "hash_database<>hash_partial");
end;
puts JSON.parse(playerblob_database.to_json);
puts "------";
puts "HASH IS OKAY!";
nil