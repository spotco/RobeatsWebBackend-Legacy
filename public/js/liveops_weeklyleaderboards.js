function WeeklyLeaderboardList(_params) {
	var rtv = {}
	
	var _list = null;
	var _proto = null;
	var _week_leaderboards = [];
	var _last_loaded_data_leaderboards = [];
	
	rtv.initialize = function() {
		_list = $("#weekly_leaderboard_section .display_list")
		_proto = $("#weekly_leaderboard_section .display_list_element")
		_proto.detach()
		
		$("#weekly_leaderboard_section .save").click(function(){
			_params.clearout();
			rtv.save();
		})
		
		$("#weekly_leaderboard_section .random_generate").click(function(){
			_params.clearout();
			rtv.random_generate();
		})
	}
	
	rtv.refresh_ui = function() {
		_list.empty()
		_week_leaderboards.length = 0;
		$("#weekly_leaderboard_section .week").text(_params._selected_week)

		SPRequest.get_json("/leaderboards/liveops_get?weekid="+_params._selected_week,function(success, str, leaderboard_data) {
			_week_leaderboards = leaderboard_data
			_last_loaded_data_leaderboards = Array.from(leaderboard_data)
			render_items_fn()
		})
	}
	
	function render_items_fn() {
		_week_leaderboards.sort(function(a,b){ return a.LeaderboardID - b.LeaderboardID})
		
		_list.empty()
		
		_week_leaderboards.forEach(function(itr_leaderboard){
			var itr_element = _proto.clone();
			_list.append(itr_element)
			
			var render_info = function() {
				itr_element.find(".leaderboardid").text(itr_leaderboard.LeaderboardID)
				itr_element.find(".songkey").text(itr_leaderboard.SongKey)
				itr_element.find(".difficulty").text(_params._info_db.songkey_prop(itr_leaderboard.SongKey,"Difficulty"))
				itr_element.find(".songname").val(_params._info_db.songkey_prop(itr_leaderboard.SongKey,"Name"))
				itr_element.find(".colors").text(_params._info_db.songkey_color_list(itr_leaderboard.SongKey).reduce(function(prev,cur) {return prev + ColorValueToName[cur] + ","}, ""))
				itr_element.find(".itrweek").text(itr_leaderboard.WeekID)

				itr_element.find(".price").val(itr_leaderboard.EntryCost)
				itr_element.find(".pricetype").val(itr_leaderboard.EntryCostType)
				
				var missing_color_values = Object.values(Color).reduce(function(map,obj) { map[obj] = true; return map }, {})
				_week_leaderboards.forEach(function(itr_leaderboard){
					if (_params._info_db.songkey_color_list(itr_leaderboard.SongKey).length > 0) {
						delete missing_color_values[_params._info_db.songkey_color_list(itr_leaderboard.SongKey)[0]]
					}
				})
				if (Object.keys(missing_color_values).length > 0) {
					$("#weekly_leaderboard_section .missing_colors").html("<br/>Missing Colors:" +
						Object.keys(missing_color_values).reduce(function(str,val){ return str + ColorValueToName[val] + "," },"")
					)
				} else {
					$("#weekly_leaderboard_section .missing_colors").html("")
				}
			}
			render_info()
			
			itr_element.find(".songname").keypress(function(e){ if(e.which == 13) $(this).blur(); }).autocomplete({
				source: _params._info_db.get_available_songnames(),
				change: function() {
					var tar_name = itr_element.find(".songname").val();
					itr_leaderboard.SongKey = _params._info_db.songname_to_songkey(tar_name)
					render_info();
				}
			})
			itr_element.find(".price").change(function(){
				itr_leaderboard.EntryCost = parseInt(itr_element.find(".price").val())
				render_info();
			})
			itr_element.find(".pricetype").change(function(){
				itr_leaderboard.EntryCostType = parseInt(itr_element.find(".pricetype").val());
				render_info();
			})
		})
	}
	
	rtv.save = function() {
		if (_params.options.GuardWeeklyLeaderboards == true) {
			if (_last_loaded_data_leaderboards.length > 0) {
				return _params.out(String.format("[ERROR] Did not save weekly leaderboards, _last_loaded_data_leaderboards({0}).",
					_last_loaded_data_leaderboards.length
				))
			}
		}
		
		SPRequest.post_json(
			"/leaderboards/create",
			{
				pw: _params.pw(),
				json: JSON.stringify(_week_leaderboards)
			},
			function(success, response_text) {
				if (success == true) {
					_params.out("/leaderboards/create SUCCESS:"+response_text)
				} else {
					_params.out("/leaderboards/create ERROR:"+response_text);
				}
			}
		);
	}
	
	rtv.random_generate = function() {
		_week_leaderboards.length = 0
		
		function random_element(tar_list) {
			return tar_list[Math.floor(Math.random()*tar_list.length)]
		}
		
		var song_datas = []
		function fn_add_song_datas() {
			song_datas.sort(function(a,b){
				return a.Difficulty - b.Difficulty
			})
			
			song_datas.forEach(function(itr,i){
				_week_leaderboards.push({
					LeaderboardID:i,
					SongKey:itr.SongID,
					WeekID: _params._selected_week,
					EntryCost: 500,
					EntryCostType: 0
				})
			})
			render_items_fn()
		}
		
		function fn_add_random_elements(normal_count, hard_count) {
			for (var i = 0; i < normal_count; i++) {
				song_datas.push(random_element(_params._info_db.all_non_vip_songs().filter(function(song_data){
					if (song_datas.indexOf(song_data) != -1) { return false; }
					return song_data.AudioMod == 0
				})))
			}
			for (var i = 0; i < hard_count; i++) {
				song_datas.push(random_element(_params._info_db.all_non_vip_songs().filter(function(song_data){
					if (song_datas.indexOf(song_data) != -1) { return false; }
					return song_data.AudioMod == 1
				})))
			}
		}
		
		if (_params.options.WeeklyLeaderboardsRandomCheckLastWeekArtistEvent == true) {
			SPRequest.get_json("/liveops/get_day_event?dayid="+(_params._selected_day-7), function(success, str, prev_week_event_data) {
				var prev_week_artist_event_info = day_items_get_artistevent_info(prev_week_event_data.Events)
				if (prev_week_artist_event_info.has_artistevt == true) {
					for (var i = 0; i < 2; i++) {
						song_datas.push(random_element(_params._info_db.artisteventkey_prop(prev_week_artist_event_info.artistevt_id, "SongKeys")
							.map(function(song_key){
								return _params._info_db.songkey_to_songdata(song_key)
							})
							.filter(function(song_data){
								if (song_datas.indexOf(song_data) != -1) { return false; }
								return song_data.AudioMod == 0
							})
						))
					}
					for (var i = 0; i < 2; i++) {
						song_datas.push(random_element(_params._info_db.artisteventkey_prop(prev_week_artist_event_info.artistevt_id, "SongKeys")
							.map(function(song_key){
								return _params._info_db.songkey_to_songdata(song_key)
							})
							.filter(function(song_data){
								if (song_datas.indexOf(song_data) != -1) { return false; }
								return song_data.AudioMod == 1
							})
						))
					}
					fn_add_random_elements(2,2)
				} else {
					fn_add_random_elements(4,4)
				}
				
				fn_add_song_datas()
			})
			
		} else {
			fn_add_random_elements(4,4)
			fn_add_song_datas()
		}
	}
	
	return rtv
}