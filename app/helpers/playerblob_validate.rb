require_dependency 'util'

module Playerblob_Validate
	
	VALIDATE_TO_PLAYERBLOB = Playerblob.new
	
	def validate
		self.instance_variables.each { |instance_var_internal|
			instance_var = instance_var_internal[1..-1].to_sym
			
			instance_value = self.send(instance_var)
			throw instance_var if !type_cmp(instance_value, VALIDATE_TO_PLAYERBLOB.send(instance_var))
			
			if instance_value.is_a?(Array)
				instance_value.each { |itr|
					instance_var_to_model_type(instance_var).validate_list_element(itr)
				}
			end
		}
		
		Playerblob.INSTANCE_VAR_TO_MODEL_TYPE().each { |var, type|
			list = self.send(var)
			var_unique_key = type.get_unique_key()
			contained_keys = {}
			list.each { |itr|
				itr_unique_key = itr[var_unique_key]
				if contained_keys.key?(itr_unique_key)
					throw "playerblob(%d) %s contains duplicate uniquekey(%s)" % [@UserId, var.to_s, itr_unique_key.to_s]
				end
				contained_keys[itr_unique_key]
			}
		}
		
		if @LastUpdatedDay <= 0
			@LastUpdatedDay = get_day_id()
		end
		
	end
end