require_dependency 'redisutil'

$not_in_guild_id = -1

def rbxid_guildid_redis_key(rbxid) return "rbxid(%d)_guildid" % rbxid end

def get_rbxid_guildid(rbxid)
	redis_key = rbxid_guildid_redis_key(rbxid)
	redis_cached_value = redis_get(redis_key)
	rtv = $not_in_guild_id
	if redis_cached_value.nil?
		tar_membership = PlayerGuildMembership.where(:player_id => Player.player_rbxid_to_playerid(rbxid)).first
		if tar_membership.nil?
			redis_set(redis_key, $not_in_guild_id, $PARTIAL_EXPIRE_TIME)
		else
			redis_set(redis_key, tar_membership.guild_id, $PARTIAL_EXPIRE_TIME)
			rtv = tar_membership.guild_id
		end
	else
		rtv = redis_cached_value.to_i
	end
	return rtv
end

def update_rbxid_guildid(rbxid, tar_membership)
	redis_key = rbxid_guildid_redis_key(rbxid)
	redis_set(redis_key, tar_membership.guild_id)
end

def clear_rbxid_guildid(rbxid)
	redis_key = rbxid_guildid_redis_key(rbxid)
	redis_set(redis_key, $not_in_guild_id)
end

def guild_player_contribution_max()
	return 25000
end