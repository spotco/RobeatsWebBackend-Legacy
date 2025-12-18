require_dependency 'util'
require_dependency 'redisutil'

module Playerblob_Class_CreateFromStore
	
	$EXPIRE_TIME = 12.hours
	DEFAULT_PLAYERBLOB = Playerblob.new
		
	def create_from_stored_for_rbxid_dayid(rbxid, dayid)
		rtv = Playerblob.__create_from_redis_for_rbxid_dayid(rbxid, dayid)
		if !rtv.nil?
			return rtv
		end
		rtv = Playerblob.__create_from_database_for_rbxid_dayid(rbxid, dayid)
		Playerblob.__store_to_redis_for_rbxid_dayid(rbxid, dayid, rtv)
		
		Playerblob.INSTANCE_VAR_TO_MODEL_TYPE().each { |instance_var, model_type|
			model_type.validate_properties_from_json(rtv.send(instance_var))
		}
		
		rtv.validate()
		
		return rtv
	end
	
	def create_from_json_str(json_str)
		json_obj = JSON.parse(json_str, {:symbolize_names => true})
		rtv = Playerblob.new
		
		rtv.instance_variables.each { |instance_var_internal|
			instance_var = instance_var_internal.to_s[1..-1].to_sym
			if json_obj[instance_var] == nil
				next
			end
			rtv.send_write(instance_var, json_obj[instance_var])
		}
		
		Playerblob.INSTANCE_VAR_TO_MODEL_TYPE().each { |instance_var, model_type|
			model_type.validate_properties_from_json(rtv.send(instance_var))
		}
		
		rtv.validate()
		
		return rtv
	end
	
	def __redis_playerblob_key_for_rbxid_dayid(rbxid, dayid)
		throw :__redis_playerblob_key_for_rbxid if !rbxid.is_a?(Integer)
		throw :__redis_playerblob_key_for_rbxid if !dayid.is_a?(Integer)
		return "playerblob_rbxid(%d)_dayid(%d)" % [rbxid, dayid]
	end
	
	def __create_from_redis_for_rbxid_dayid(rbxid, dayid)
		rtv_str = redis_get(Playerblob.__redis_playerblob_key_for_rbxid_dayid(rbxid, dayid))
		return nil if rtv_str.nil?
		return Playerblob.create_from_json_str(rtv_str)
	end
	
	def __store_to_redis_for_rbxid_dayid(rbxid, dayid, playerblob)
		key = Playerblob.__redis_playerblob_key_for_rbxid_dayid(rbxid, dayid)
		redis_set(key, playerblob.to_json_str(), $EXPIRE_TIME)
	end

	def __create_from_database_for_rbxid_dayid(rbxid, dayid)
		rtv = Playerblob.new
		
		tar_player = Player.get_create_player(rbxid)
		
		rtv.LastModifiedTime = tar_player.last_modified
		
		Playerblob.INSTANCE_VAR_TO_PLAYERMODEL_VAR().each { |instance_var, model_var|
			val = tar_player.send(model_var)
			if val.nil? then
				val = DEFAULT_PLAYERBLOB.send(instance_var)
			end
			
			rtv.send_write(
				instance_var,
				val
			)
		}
		
		Playerblob.INSTANCE_VAR_TO_MODEL_TYPE().each { |instance_var, model_class|
			partial = model_class.get_partial_for_rbxid(rbxid)
			if partial.nil? then
				model_class.create_playerblob_from_database(rtv, tar_player, rbxid, dayid)
			else
				rtv.send_write(instance_var, partial)
			end
			model_class.write_partial_for_playerblob_rbxid(rtv, rbxid)
		}
		
		return rtv
	end
	
	def clear_cache_rbxid(rbxid)
		clear_cached_partials_rbxid(rbxid)
		clear_cached_playerblob_rbxid(rbxid)
	end
	
	def clear_cached_playerblob_rbxid(rbxid)
		redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(rbxid,get_day_id()))
	end
	
	def clear_cached_partials_rbxid(rbxid)
		Playerblob.INSTANCE_VAR_TO_MODEL_TYPE().each { |instance_var, model_class|
			redis_del(model_class.cache_partial_key_for_rbxid(rbxid))
		}
	end
	
end