$PARTIAL_EXPIRE_TIME = 24.hours

def redis_get(key)
	rtv = nil
	begin
		rtv = $redis.get(key)
	rescue
	end
	return rtv
end

def redis_mget(keylist)
	rtv = nil
	begin
		rtv = $redis.mget(keylist)
	rescue
	end
	return rtv
end

def redis_set(key, value, expire = nil)
	begin
		$redis.set(key, value)
		if !expire.nil?
			$redis.expire(key, expire.seconds.to_i)
		end
	rescue
	end
end

def redis_set_obj(key, value, expire = nil)
	redis_set(key, value.to_json(), expire)
end

def redis_get_obj(key)
	redis_result = redis_get(key)
	obj_result = nil
	if !redis_result.nil? then
		begin
			obj_result = JSON.parse(redis_result, {:symbolize_names => true})
		rescue
		end
	end
	return obj_result
end

def redis_set_int(key, value, expire = nil)
	redis_set(key, value.to_i, expire)
end

def redis_get_int(key)
	redis_result = redis_get(key)
	if !redis_result.nil?
		return redis_result.to_i
	end
	return nil
end

def redis_del(key)
	begin
		$redis.del(key)
	rescue
	end
end

def redis_info
	rtv = {}
	begin
		rtv = $redis.info()
	rescue
	end
	return rtv
end