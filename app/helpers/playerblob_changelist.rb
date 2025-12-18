module Playerblob_Changelist
		
	def is_basic_type(var)
		return var.is_a?(Integer) || var.is_a?(Float) || var.is_a?(Boolean) || var.is_a?(String)
	end
	
	def create_changelist_item(prop, value, target = nil, uniquekey = nil, oldvalue = nil)
		# if item[:Target].nil?
		# 	apply_changelistitem_basic_type_property(item, tar_player)
		#
		# elsif item[:Property].nil? && item[:Value].nil?
		# 	apply_changelistitem_list_remove(item, tar_player, dayid)
		#
		# elsif item[:Property].nil?
		# 	apply_changelistitem_list_add(item, tar_player, dayid)
		#
		# else
		# 	apply_changelistitem_list_modify(item, tar_player, dayid)
		return {
			:Property => prop, #listobj instance_var to target
			:Value => value, #value to set property to
			:Target => target, #playerblob instance_var list to target
			:UniqueKey => uniquekey, #uniquekey to perform action on
			:OldValue => oldvalue
		}
	end

	def get_changelist_for_playerblob_lists_with_target_and_uniquekey(self_list, tar_list, target, uniquekey)
		rtv = []
	 	self_uniquekey_to_obj = {}
		tar_uniquekey_to_obj = {}
		
		self_list.each { |itr|
			throw uniquekey if itr[uniquekey].nil?
			self_uniquekey_to_obj[itr[uniquekey]] = itr
		}
		tar_list.each { |itr|
			throw uniquekey if itr[uniquekey].nil?
			tar_uniquekey_to_obj[itr[uniquekey]] = itr
		}
		
		tar_uniquekey_to_obj.each { |key, tar_itr| 
			self_itr = self_uniquekey_to_obj[key]
			if self_itr.nil?
				rtv.push(create_changelist_item( #create
					nil,
					tar_itr,
					target,
					key
				))
				next
			end
			
			tar_itr.each { |tar_prop, tar_value|
				#throw "ERR:playerblob_changelist prop(%s) self_itr(%s) tar_itr(%s)" % [tar_prop.to_s, self_itr.to_s, tar_itr.to_s] if self_itr[tar_prop].nil?
				
				#self_itr({:Index=>1, :MaterialID=>36, :Count=>1, :StartDate=>1613865152, :Price=>1000, :Purchased=>false, :PurchasedBy=>\\\"\\\"}) 
				#tar_itr({:SellerName=>\\\"\\\", :StartDate=>1613865152, :SellerID=>103972519, :Count=>1, :PurchasedBy=>\\\"\\\", :MaterialID=>36, :Purchased=>false, :Price=>1000, :Index=>1})\"
				#skip if property exists on target, but self does not have (MarketplaceSale on client has SellerName and SellerID, not stored)
				next if self_itr[tar_prop].nil?
				next if tar_prop == uniquekey
				
				is_submodel_type, submodel_type = instance_var_and_property_to_sub_model_type(target, tar_prop)
				if is_submodel_type == true
					old_value = self_itr[tar_prop]
				  has_change, changed_value = submodel_type.changelist_handle_submodel_type(
						tar_value,
						old_value
					)
					if has_change
						rtv.push(create_changelist_item( #modified (sublist)
							tar_prop,
							changed_value,
							target,
							key,
							old_value
						))
					end

				elsif tar_value != self_itr[tar_prop] #modified
					rtv.push(create_changelist_item(
						tar_prop,
						tar_value,
						target,
						key,
						old_value
					))
				end
			}
		}
		
		self_uniquekey_to_obj.each { |key, self_itr| 
			tar_itr = tar_uniquekey_to_obj[key]
			if tar_itr.nil? #remove
				rtv.push(create_changelist_item(
					nil,
					nil,
					target,
					key
				))
			end
		}
		
		return rtv
	end
	
	def get_changelist_to_playerblob(tar_playerblob)
		rtv = []
		self.instance_variables.each { |instance_var_internal|
			instance_var = instance_var_internal[1..-1].to_sym
			self_var_val = self.send(instance_var)
			tar_var_val = tar_playerblob.send(instance_var)
			
			if is_basic_type(self_var_val)
				next if self_var_val == tar_var_val
				rtv.push(create_changelist_item(
					instance_var,
					tar_var_val
				))
				
			else
				list_changelist = get_changelist_for_playerblob_lists_with_target_and_uniquekey(
					self_var_val,
					tar_var_val,
					instance_var,
					uniquekey_for_instance_var(instance_var)
				)
				list_changelist.each { |itr|
					rtv.push(itr)
				}
				
			end
		}
		return rtv
	end

	def apply_changelist_for_day(changelist, dayid)
		last_modified = Time.now.to_i
		tar_player = Player.get_create_player(@UserId)
		if tar_player.banned then
			throw "player(%d) is banned" % [@UserId]
		end
		ActiveRecord::Base.transaction do
			tar_player.lock!
			
			on_success_callbacks = []
			changelist.each { |item| 
				if item[:Target].nil?
					apply_changelistitem_basic_type_property(item, tar_player)
				
				elsif item[:Property].nil? && item[:Value].nil?
					on_success_callbacks << apply_changelistitem_list_remove(item, tar_player, dayid)
					
				elsif item[:Property].nil?
					on_success_callbacks << apply_changelistitem_list_add(item, tar_player, dayid)
					
				else
					on_success_callbacks << apply_changelistitem_list_modify(item, tar_player, dayid)
					
				end
			}
			tar_player.last_modified = last_modified
			validate()
			on_success_callbacks.each { |fn|
				fn.call()
			}
			tar_player.save()
		end
		self.LastModifiedTime = last_modified
	end
	
	DEFAULT_PLAYERBLOB = Playerblob.new
	
	def apply_changelistitem_basic_type_property(item, tar_player)
		# tmp1 = Playerblob.create_from_stored_for_rbxid_dayid(0, 0); tmp2 = Playerblob.new; tmp2.CoinCurrency = Random.rand(100); tmp2.StarCurrency = Random.rand(100); tmp1.apply_changelist(tmp1.get_changelist_to_playerblob(tmp2))
		
		instance_var = item[:Property]
		value = item[:Value]
		
		if instance_var == :LastModifiedTime
			return #skip this
		end
		if instance_var == :UserId
			throw "apply_changelistitem_basic_type_property attempting to change UserId(%d)" % [value]
		end
		
		playermodel_var_result = instance_var_to_playermodel_var(instance_var)
		
		tar_player.send_write(playermodel_var_result, value)
		if value.nil? then
			value = DEFAULT_PLAYERBLOB.send(instance_var)
		end
		
		self.send_write(instance_var, value)
	end
	
	def apply_changelistitem_list_remove(item, tar_player, dayid)
		instance_var = item[:Target]
		model_type = instance_var_to_model_type(instance_var)
		model_type.changelist_remove_item(item, tar_player, dayid)
		
		uniquekey = item[:UniqueKey]
		self.send_write(instance_var, self.send(instance_var).select {|x|
			x[model_type.get_unique_key()] != uniquekey
		})
		
		return lambda { model_type.write_partial_for_playerblob_rbxid(self, tar_player.rbxid) }
	end
	
	def apply_changelistitem_list_add(item, tar_player, dayid)
		instance_var = item[:Target]
		model_type = instance_var_to_model_type(instance_var)
		model_type.changelist_add_item(item, tar_player, dayid)
		
		value = item[:Value]
		self.send_write(instance_var, self.send(instance_var).push(value))
		
		return lambda { model_type.write_partial_for_playerblob_rbxid(self, tar_player.rbxid) }
	end
	
	def apply_changelistitem_list_modify(item, tar_player, dayid)
		instance_var = item[:Target]
		model_type = instance_var_to_model_type(instance_var)
		model_type.changelist_modify_item(item, tar_player, dayid)
		
		uniquekey = item[:UniqueKey]
		self.send(instance_var).each { |itr|
			if itr[model_type.get_unique_key()] == uniquekey
				itr[item[:Property]] = item[:Value]
			end
		}
		
		return lambda { model_type.write_partial_for_playerblob_rbxid(self, tar_player.rbxid) }
	end
	
end