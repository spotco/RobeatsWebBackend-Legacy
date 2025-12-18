//REQUEST_TYPES, _params, _state
function start_perftest_request_loop() {
	setInterval(perftest_update, 50)
}

function rand_rangei(min,max) {
	return Math.floor(Math.random() * (max - min)) + min
}

function perftest_update() {
	if (_state._active != true) {
		return
	}
	
	if (_state.can_alloc_request()) {
		var request_type = rand_rangei(REQUEST_TYPES.LOOP_GET,REQUEST_TYPES.LOOP_SYNC_NOOP+1)
		
		var req_id = _state.alloc_request(request_type)
		perform_request_of_type(request_type, function() {
			_state.finish_request(req_id)
			_params.out(_state.get_stats_display_string())
		})
	}
}

function perform_request_of_type(request_type, completefn) {
	var playerid = rand_rangei(0,_params._num_unique_players)
	
	//request_type = REQUEST_TYPES.LOOP_SYNC_EQUIPPED_ADDREMOVE
	
	if (request_type == REQUEST_TYPES.LOOP_GET) {
		SPRequest.post_json(
			"playerblob/get_blob", 
			_params.request_params({ rbxid: playerid, spid: _state._spid, dayid: _state._dayid }), 
			function(suc, text, json) {
				_state._rbxid_to_playerblob[playerid] = json
				completefn()
			}
		)
		return
			
	} else if (request_type == REQUEST_TYPES.LOOP_SYNC_SONGINVENTORY_COUNT) {
		playerblob_modify_songinventory_count(_state._rbxid_to_playerblob[playerid])
		
	} else if (request_type == REQUEST_TYPES.LOOP_SYNC_SONGINVENTORY_ADDREMOVE) {
		playerblob_modify_songinventory_addremove(_state._rbxid_to_playerblob[playerid])
		
	} else if (request_type == REQUEST_TYPES.LOOP_SYNC_SONGSHOPDAYINFO_COUNT) {
		playerblob_modify_songshopdayinfo_count(_state._rbxid_to_playerblob[playerid])
		
	} else if (request_type == REQUEST_TYPES.LOOP_SYNC_OWNEDEQUIPMENT_ADDREMOVE) {
		playerblob_modify_ownedequipment_addremove(_state._rbxid_to_playerblob[playerid])
		
	} else if (request_type == REQUEST_TYPES.LOOP_SYNC_EQUIPPED_ADDREMOVE) {
		playerblob_modify_equipped_addremove(_state._rbxid_to_playerblob[playerid])
		
	} else if (request_type == REQUEST_TYPES.LOOP_SYNC_EQUIPPED_VISIBLE) {
		playerblob_modify_equipped_visible(_state._rbxid_to_playerblob[playerid])
		
	} else if (request_type == REQUEST_TYPES.LOOP_SYNC_DAYMISSIONPROGRESS_COUNT) {
		playerblob_modify_daymissionprogress_count(_state._rbxid_to_playerblob[playerid])
		
	} else if (request_type == REQUEST_TYPES.LOOP_SYNC_COINCURRENCY_COUNT) {
		playerblob_modify_coincurrency_count(_state._rbxid_to_playerblob[playerid])
		
	} else if (request_type == REQUEST_TYPES.LOOP_SYNC_NOOP) {
		
	}
		
	SPRequest.post_json(
		"playerblob/sync_blob",
		_params.request_params({ rbxid: playerid, spid: _state._spid, blob: JSON.stringify(_state._rbxid_to_playerblob[playerid]), dayid: _state._dayid }), 
		function (suc, text, json) {
			if (!suc) { console.error(text); }
			completefn()
		}
	)
}


function playerblob_modify_songinventory_count(playerblob) {
	if (playerblob.SongInventory.length == 0) { return; }
	playerblob.SongInventory[rand_rangei(0,playerblob.SongInventory.length)].Count = rand_rangei(0,15)
}

function playerblob_modify_songinventory_addremove(playerblob) {
	var playerblob_owned_ids = {}
	var itr = playerblob.SongInventory.forEach(function(invobj) {
		if (invobj.Key > 0) {
			playerblob_owned_ids[invobj.Key] = true
		}
	})
	
	var all_songkeys = _params._info_db.all_songs().map(function(i){ return i.SongID })
	var all_owned_songkeys = all_songkeys.filter(function(itr){ return playerblob_owned_ids[itr] == true; })
	var all_available_songkeys = all_songkeys.filter(function(itr){ return playerblob_owned_ids[itr] != true; })
	
	var do_add = false
	var do_remove = false
	var rand = rand_rangei(0,2)
	if (all_owned_songkeys.length > 0 && all_available_songkeys.length > 0) {
		if (rand == 0) {
			do_add = true
		} else {
			do_remove = true
		}
	} else if (all_owned_songkeys.length > 0) {
		do_remove = true
	} else if (all_available_songkeys.length > 0) {
		do_add = true
	}
	
	if (do_add) {
		var tar_key = all_available_songkeys[0]
		playerblob.SongInventory = playerblob.SongInventory.filter(function(itr){ return itr.Key != tar_key })
		playerblob.SongInventory.push({
			Key: tar_key, Count: 1
		})
		
	} else if (do_remove) {
		var tar_key = all_owned_songkeys[0]
		playerblob.SongInventory = playerblob.SongInventory.filter(function(itr){ return itr.Key != tar_key })
		
	}
}

function playerblob_modify_songshopdayinfo_count(playerblob) {
	if (playerblob.SongShopDayInfo.length == 0) { return; }
	playerblob.SongShopDayInfo[rand_rangei(0,playerblob.SongShopDayInfo.length)].Count = rand_rangei(0,1)
}

function playerblob_modify_ownedequipment_addremove(playerblob) {
	var rand = rand_rangei(0,2)
	var equipstr = playerblob_equip_str(playerblob)
	if (rand == 0 && playerblob.OwnedEquipment.length > 0) {
		var removed = playerblob.OwnedEquipment.pop()
		
	} else {
		var use_ownid = 0
		while(playerblob.OwnedEquipment.filter(function(itr){ return itr.OwnedID == use_ownid }).length > 0) {
			use_ownid++;
		}
		
		playerblob.OwnedEquipment.push({
			EquipmentID: 1,
			OwnedID: use_ownid
		})
		
	}
}

function playerblob_equip_str(playerblob) {
	var rtv = "["
	playerblob.OwnedEquipment.forEach(function(itr){
		rtv += itr.OwnedID+","
	})
	return rtv + "]"
}

function playerblob_modify_equipped_addremove(playerblob) {
	var equipped_ownedids = {}
	var any_equipped_ownedid = null
	for (var i = 0; i < playerblob.Equipped.length; i++) {
		var ownedid = playerblob.Equipped[i].OwnedID
		equipped_ownedids[ownedid] = true
		any_equipped_ownedid = ownedid
	}
	
	var unequipped_ownedids = []
	for (var i = 0; i < playerblob.OwnedEquipment.length; i++) {
		var ownedid = playerblob.OwnedEquipment[i].OwnedID
		if (equipped_ownedids[ownedid] != true) {
			unequipped_ownedids.push(ownedid)
		}
	}
	
	var rand = rand_rangei(0,2)
	if ((rand == 0 || playerblob.Equipped.length == 0) && unequipped_ownedids.length > 0) {
		playerblob.Equipped.push({
			OwnedID: unequipped_ownedids[0],
			Visible: true
		})
		
	} else if (any_equipped_ownedid != null) {
		playerblob.Equipped = playerblob.Equipped.filter(function(itr) { return itr.OwnedID != any_equipped_ownedid })
	}
}

function playerblob_modify_equipped_visible(playerblob) {
	if (playerblob.Equipped.length == 0) {
		playerblob_modify_equipped_addremove(playerblob)
		if (playerblob.Equipped.length == 0) { return }
	}
	playerblob.Equipped[0].Visible = (rand_rangei(0,2) == 0) ? true : false
}

function playerblob_modify_daymissionprogress_count(playerblob) {
	if (playerblob.DayMissionProgress.length == 0) { return; }
	playerblob.DayMissionProgress[rand_rangei(0,playerblob.DayMissionProgress.length)].Count = rand_rangei(0,10)
}

function playerblob_modify_coincurrency_count(playerblob) {
	playerblob.CoinCurrency = rand_rangei(0,1000)
}

