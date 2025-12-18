
var _params = {
	_num_unique_players: 0,
	_max_simul: 0,
	_pw: "",
	_info_db: InfoDb(),
	
	out: function(text) {
		$("#display_out").text(text)
	},
	append: function(text) {
		$("#display_out").text($("#display_out").text() + "\n" + text)
	},
	request_params: function(request_params) {
		var rtv = { __apikey: _params._pw, can_reset: true }
		Object.keys(request_params).forEach(function(itr){
			rtv[itr] = request_params[itr]
		})
		return rtv
	}
}

var REQUEST_TYPES = {
	INITIALIZE_GET: 0,
	INITIALIZE_SYNC: 1,
	
	LOOP_GET: 2,
	LOOP_SYNC_SONGINVENTORY_COUNT: 3,
	LOOP_SYNC_SONGINVENTORY_ADDREMOVE: 4,
	LOOP_SYNC_SONGSHOPDAYINFO_COUNT: 5,
	LOOP_SYNC_OWNEDEQUIPMENT_ADDREMOVE: 6,
	LOOP_SYNC_EQUIPPED_ADDREMOVE: 7,
	LOOP_SYNC_EQUIPPED_VISIBLE: 8,
	LOOP_SYNC_DAYMISSIONPROGRESS_COUNT: 9,
	LOOP_SYNC_COINCURRENCY_COUNT: 10,
	LOOP_SYNC_NOOP: 11
}

var _state = {
	_rbxid_to_playerblob: {},
	_spid: 0,
	_dayid: 0,
	_requestid_alloc: 0,
	
	_active: false,
	_time_start: 0,
	
	_request_type_to_stats: {},
	_active_requests: [],
	get_request_count: function() { return _state._active_requests.length },
	can_alloc_request: function() { return _state._active_requests.length <= _params._max_simul },
	alloc_request: function(type) {
		var rtv = {
			_id: _state._requestid_alloc++,
			_type: type,
			_start_time: (new Date()).getTime()
		}
		_state._active_requests.push(rtv)
		return rtv._id
	},
	finish_request: function(id) {
		for (var i = 0; i < _state._active_requests.length; i++) {
			var itr = _state._active_requests[i]
			if (itr._id == id) {
				_state.track_request_finish_stats(itr)
				_state._active_requests.splice(i,1)
				return
			}
		}
	},
	track_request_finish_stats: function(request) {
		if (_state._request_type_to_stats[request._type] == null) {
			_state._request_type_to_stats[request._type] = {
				_count: 0,
				_avg_time_ms: 0
			}
		}
		var tarstats = _state._request_type_to_stats[request._type]
		var request_time_ms = (new Date()).getTime() - request._start_time
		
		tarstats._count++;
		tarstats._avg_time_ms = tarstats._avg_time_ms - (tarstats._avg_time_ms / tarstats._count)
		tarstats._avg_time_ms = tarstats._avg_time_ms + (request_time_ms / tarstats._count)	
	},
	get_stats_display_string: function() {
		var rtv = ""
		Object.keys(REQUEST_TYPES).forEach(function(request_type_name) {
			var request_type = REQUEST_TYPES[request_type_name]
			if (_state._request_type_to_stats[request_type]) {
				rtv += String.format("{0} count({1}) avg_ms({2})\n",
					request_type_name,
					_state._request_type_to_stats[request_type]._count,
					Math.floor(_state._request_type_to_stats[request_type]._avg_time_ms)
				)
			}
		})
		
		var total_count = 0
		var total_avg = 0
		
		Object.keys(REQUEST_TYPES).forEach(function(request_type_name) {
			var request_type = REQUEST_TYPES[request_type_name]
			if (request_type < REQUEST_TYPES.LOOP_GET) { return }
			if (!_state._request_type_to_stats[request_type]) { return }
			var count = _state._request_type_to_stats[request_type]._count
			
			total_count += count
		})
		
		Object.keys(REQUEST_TYPES).forEach(function(request_type_name) {
			var request_type = REQUEST_TYPES[request_type_name]
			if (request_type < REQUEST_TYPES.LOOP_GET) { return }
			if (!_state._request_type_to_stats[request_type]) { return }
			var count = _state._request_type_to_stats[request_type]._count
			var avg = _state._request_type_to_stats[request_type]._avg_time_ms
			
			total_avg += (count / total_count) * avg
		})
		
		var elapsed = (new Date()).getTime() - _state._time_start
		rtv += String.format(
			"\ntime({0} s) total_requests({1}) total_avg({2}) tp({3} req/s)\n",
			(elapsed / 1000).toFixed(2),
			total_count,
			Math.floor(total_avg),
			(total_count / (elapsed / 1000)).toFixed(2)
		)
		
		return rtv
	}
}

$(function(){
	_params.out("loading...")
	_params._info_db.initialize(function(){
		_params.out("loaded")
		$("#start").click(function(){
			$("#start").prop('disabled', true)
			$("#stop").prop('disabled', false)
			_state._active = true
			
			_params._pw = $("#pw").val()
			_params._num_unique_players = $("#num_unique_players").val()
			_params._max_simul = $("#max_simul").val()
			
			initialize_state(function() {
				_state._time_start = (new Date()).getTime()
				_params.out(_state.get_stats_display_string())
				start_perftest_request_loop()
			})
			
		})
		
		$("#stop").click(function(){
			$("#start").prop('disabled', false)
			$("#stop").prop('disabled', true)
			_state._active = false
		})
	})
})

function initialize_state(completefn) {
	_params.out("starting blob initialization...")
	SPRequest.post_json(
		"server_start/start", 
		_params.request_params({}),
		function(suc, text, json) {
			if (!suc) { _params.out(text); return; }
			
			_state._spid = json.spid
			_state._dayid = json.current_day
			
			var rbxids_to_use = []
			for (var i = 0; i < _params._num_unique_players; i++) { rbxids_to_use.push(i) }
			
			rbxids_to_use.forEach(function(id) {
				var reqid = _state.alloc_request(REQUEST_TYPES.INITIALIZE_GET)
				_params.append("-get"+id)
				SPRequest.post_json(
					"playerblob/get_blob", 
					_params.request_params({ rbxid: id, spid: _state._spid, dayid: _state._dayid }), 
					function(suc, text, json) {
						_state.finish_request(reqid)
						if (!suc) { _params.out(text); return; }
						
						reqid = _state.alloc_request(REQUEST_TYPES.INITIALIZE_SYNC)
						
						initialize_playerblob(json)
						_state._rbxid_to_playerblob[id] = json
						
						//console.log(text)
						_params.append("--sync"+id)
						SPRequest.post_json(
							"playerblob/sync_blob",
							_params.request_params({ rbxid: id, spid: _state._spid, blob: JSON.stringify(json), dayid: _state._dayid }), 
							function (suc, text, json) {
								_state.finish_request(reqid)
								if (!suc) { _params.out(text); return; }
								
								_params.append("---sync"+id+" finished remain:"+_state.get_request_count())
								if (_state.get_request_count() == 0) {
									completefn()
								}
							}
						)
					}
				)
			}) //rbxids_to_use.forEach(function(id) {
		}
	) //	SPRequest.post_json("server_start/start", 
} // function initialize_state(completefn) {
	
	function initialize_playerblob(playerblob) {
		
		//SPTMP
		//return;
		
		_params._info_db.all_songs().forEach(function(tardata){
			var tarkey = tardata.SongID
			var tarobj = playerblob.SongInventory.filter(function(itr) { return itr.Key == tarkey })[0]
			if (tarobj == null) {
				playerblob.SongInventory.push({
					Key: tarkey,
					Count: 1
				})
			}
		});
		
		[1,2,3,4,5,6,7,8].forEach(function(i) {
			var tarobj = playerblob.SongShopDayInfo.filter(function(itr) { return itr.SaleId == i})[0]
			if (tarobj == null) {
				playerblob.SongShopDayInfo.push({
					SaleId: i,
					Count: 0
				})
			}
		});
		
		_params._info_db.all_equipment().forEach(function(tardata){
			var tarkey = tardata.EquipmentID
			var tarobj = playerblob.OwnedEquipment.filter(function(itr) { return itr.EquipmentID == tarkey })[0]
			if (tarobj == null) {
				playerblob.OwnedEquipment.push({
					EquipmentID: tarkey,
					OwnedID: tarkey
				})
			}
		});
		
		playerblob.Equipped = [];
		playerblob.CoinCurrency = 0;
		
		[1,2,3,4,5,6,7,8].forEach(function(i){
			var tarobj = playerblob.DayMissionProgress.filter(function(itr) { return itr.MissionID == i})[0]
			if (tarobj == null) {
				playerblob.DayMissionProgress.push({
					MissionID: i,
					Count: 0,
					Completed: false
				})
			}
		});
	}