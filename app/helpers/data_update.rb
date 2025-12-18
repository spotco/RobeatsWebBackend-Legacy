require_dependency 'redisutil'

def table_name_to_redis_data_hash_name(table_name)
	return "data_update_hash[%s]" % table_name
end

def table_name_to_redis_data_hash_time_name(table_name)
	return "data_update_hash_time[%s]" % table_name
end

def is_updated_data(table_name, table_data)
	redis_name = table_name_to_redis_data_hash_name(table_name)
	table_data_hash = Digest::SHA256.hexdigest(table_data)
	stored_data_hash = redis_get(redis_name)
	is_updated_data = false
	if stored_data_hash.nil?
		is_updated_data = true
	elsif stored_data_hash != table_data_hash
		is_updated_data = true
	end
	
	redis_time_name = table_name_to_redis_data_hash_time_name(table_name)
	if is_updated_data
		redis_set(redis_name, table_data_hash)
		redis_set(redis_time_name, Time.now.utc.to_s)
	end
	
	table_update_time = redis_get(redis_time_name)
	if table_update_time.nil?
		table_update_time = ""
	end
	
	return is_updated_data, table_update_time, table_data_hash
end