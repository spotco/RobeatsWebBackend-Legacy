module PlayerblobListType
	
	# Override required
	def get_unique_key() throw self.name + "_get_unique_key" end
	def changelist_add_item(item, tar_player, dayid) throw throw self.name + "_changelist_add_item" end
	def changelist_remove_item(item, tar_player, dayid) throw throw self.name + "_changelist_remove_item" end
	def changelist_modify_item(item, tar_player, dayid) throw throw self.name + "_changelist_modify_item" end
	def validate_list_element(element) throw self.name + "_validate_list_element" end
	def create_playerblob_from_database(playerblob, tar_player, rbxid, dayid) throw self.name + "_create_playerblob_from_database" end
	
	# Override optional
	def get_partial_for_rbxid(rbxid) return nil end
	def write_partial_for_playerblob_rbxid(playerblob, rbxid) end
		
	# If launching a PlayerblobListType change without a full redis cache reset, override validate_properties_from_json to write default values (won't have them in the redis cached blobs)
	def validate_properties_from_json(playerblob) end
	
	def validate_playerblob_changelist(stored_playerblob, param_playerblob, changelist, dayid) end
		
	# Shared behaviour
	def cache_partial_key_for_rbxid(rbxid) return self.name + "_partial[" + rbxid.to_s + "]" end
end

module PlayerblobSubListType
	def changelist_handle_submodel_type(old_value,cur_value) throw self.name + "_changelist_handle_submodel_type" end
end
