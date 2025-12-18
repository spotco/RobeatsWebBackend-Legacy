function DailyMissionList(_params) {
	var rtv = {}
	
	var _daily_mission_list = null;
	var _daily_mission_element_proto = null;
	
	var _daily_missions = []
	var _add_element_fn = null;
	var _render_day_items_fn = null;
	
	var _sort_mode = -1
	
	rtv.initialize = function() {
		_daily_mission_list = $("#daily_mission_section .display_list")
		_daily_mission_element_proto = $("#daily_mission_section .display_list_element")
		
		_daily_mission_element_proto.find(".missiontype").empty();
		$.each(MissionType, function(key, value) {
			_daily_mission_element_proto.find(".missiontype").append($('<option>', {
				value: value,
				text: key
			}));
		});
		
		_daily_mission_element_proto.find(".missiondifficulty").empty();
		$.each(Difficulty, function(key, value) {
			_daily_mission_element_proto.find(".missiondifficulty").append($('<option>', {
				value: value,
				text: key
			}));
		});
		
		_daily_mission_element_proto.find(".rewardtype").empty();
		$.each(RewardType, function(key, value) {
			_daily_mission_element_proto.find(".rewardtype").append($('<option>', {
				value: value,
				text: key
			}));
		});
		
		_daily_mission_element_proto.detach()

		$("#daily_mission_section .add_element").click(function(){
			_add_element_fn();
		})
		
		$("#daily_mission_section .random_generate").click(function(){
			rtv.random_generate();
		})

		$("#daily_mission_section .save").click(function(){
			_params.clearout();
			rtv.save();
		})
		
		$("#daily_mission_section .sort_mode").change(function(){
			_sort_mode = $("#daily_mission_section .sort_mode").val()
			_render_day_items_fn();
		})
	}
	
	rtv.refresh_ui = function() {
		_daily_mission_list.empty()
		_daily_missions = []

		SPRequest.get_json("/mission/get?dayid="+_params._selected_day,function(success, str, mission_data) {
			_daily_missions = mission_data.Daily;
			
			_add_element_fn = function() {
				var missionid = 1;
				while (_daily_missions.reduce(function(cur,val){ return cur && (val.ID != missionid) }, true) != true) {
					missionid++;
				}
				_daily_missions.push({
					ID: missionid,
					Type: 0,
					Difficulty: 0,
					TargetSong: -1,
					Count: 1,
					PlayersRequired: 1,
					RewardType: 0,
					RewardAmount: 0
				})
				_render_day_items_fn();
			}
			_replace_day_items_fn = function(daily_missions) {
				_daily_missions = daily_missions
				_render_day_items_fn()
			}
			_render_day_items_fn = function() {
				_daily_mission_list.empty()
				
				var use_list = _daily_missions.filter(function(itr){ 
					if (_sort_mode < 0) {
						return true;
					} else {
						return itr.Difficulty == _sort_mode
					}
				})
				use_list.sort(function(a,b){
					return a.ID - b.ID
				})
				
				use_list.forEach(function(itr_mission) {
					var itr_element = _daily_mission_element_proto.clone();
					_daily_mission_list.append(itr_element)
					
					var render_info = function() {
						itr_element.find(".missionid").text(itr_mission.ID)
						itr_element.find(".missiontype").val(itr_mission.Type)
						itr_element.find(".missiondifficulty").val(itr_mission.Difficulty)
						if (itr_mission.TargetSong > 0) {
							itr_element.find(".songname").val(_params._info_db.songkey_prop(itr_mission.TargetSong,"Name"))
							itr_element.find(".songdifficulty").text(_params._info_db.songkey_prop(itr_mission.TargetSong,"Difficulty"))
						} else {
							itr_element.find(".songname").val("")
							itr_element.find(".songdifficulty").text("-")
						}
						itr_element.find(".songkey").text(itr_mission.TargetSong)
						itr_element.find(".count").val(itr_mission.Count)
						itr_element.find(".playersrequired").val(itr_mission.PlayersRequired)
						itr_element.find(".rewardtype").val(itr_mission.RewardType)
						itr_element.find(".rewardamount").val(itr_mission.RewardAmount)
						
						update_duplicate_display()
						update_notforsale_display()
					}
					itr_element.find(".songname").keypress(function(e){ if(e.which == 13) $(this).blur(); }).autocomplete({
						source: _params._info_db.get_all_songnames(),
						change: function() {
							var tar_name = itr_element.find(".songname").val();
							itr_mission.TargetSong = _params._info_db.songname_to_songkey(tar_name)
							render_info();
						}
					})
					
					var add_changed = function(css_str, mission_param) {
						itr_element.find(css_str).change(function(){
							itr_mission[mission_param] = parseInt(itr_element.find(css_str).val());
							render_info();
						})
					}
					add_changed(".missiontype","Type")
					add_changed(".missiondifficulty","Difficulty")
					add_changed(".count","Count")
					add_changed(".playersrequired","PlayersRequired")
					add_changed(".rewardtype","RewardType")
					add_changed(".rewardamount","RewardAmount")
					
					render_info();
				}) //use_list.forEach(function(itr_mission) {
				
				function update_duplicate_display() {
					var songid_to_count = {}
					_daily_missions.forEach(function(itr_mission){
						if (itr_mission.TargetSong == -1) {
						} else if (songid_to_count[itr_mission.TargetSong] == null) {
							songid_to_count[itr_mission.TargetSong] = 1
						} else {
							songid_to_count[itr_mission.TargetSong]++;
						}
					})
					
					var has_any_above_1 = false
					var duplicate_text = ""
					Object.keys(songid_to_count).forEach(function(k) {
						if (songid_to_count[k] > 1) {
							duplicate_text += (_params._info_db.songkey_prop(k,"Name") + ",")
						}
					})
					$("#daily_mission_section .duplicates").text(duplicate_text)
				}
				
				function update_notforsale_display() {
					if (_params._songlist.get_day_items() == null || _params._dayeventlist.get_day_items() == null)
					{
						setTimeout(function() {
							update_notforsale_display()
						}, 1000)
						return
					}
					
					var day_songs = {}
					_params._songlist.get_day_items().forEach(function(itr) {
						if (itr.SaleComboKey == null) {
							_params._info_db.songkey_all_modes_list(itr.SongKey).forEach(function(itr_songkey){
								day_songs[itr_songkey] = true
							})
						}
					})
					
					_params._dayeventlist.get_day_items().forEach(function(itr_day_item){
						if (itr_day_item.Param1 == DayEventType.ArtistEvent) {
							_params._info_db.artisteventkey_prop(itr_day_item.Param2, "SongKeys").forEach(function(itr_songkey){
								day_songs[itr_songkey] = true
							})
						}
					})
					
					var text = ""
					_daily_missions.forEach(function(itr_mission){
						if (itr_mission.TargetSong == -1) return; 
						if (day_songs[itr_mission.TargetSong] != true && _params._info_db.songkey_prop(itr_mission.TargetSong, "AudioMod") != AudioMod.Easy) {
							text += (_params._info_db.songkey_prop(itr_mission.TargetSong,"Name") + ",")
						}
					})
					$("#daily_mission_section .notforsale").text(text)
				}
					
			} //_render_day_items_fn = function() {
				
			_render_day_items_fn()
			
		})
	}
	
	rtv.save = function() {
		console.log(_daily_missions)
		SPRequest.post_json(
			"/mission/daily/create",
			{
				pw: _params.pw(),
				json: JSON.stringify([{
					Day: _params._selected_day,
					Missions: _daily_missions
				}])
			},
			function(success, response_text) {
				if (success == true) {
					_params.out("/mission/daily/create SUCCESS:"+response_text)
				} else {
					_params.out("/mission/daily/create ERROR:"+response_text);
				}
			}
		);
	}
	
	rtv.random_generate = function() {
		GenerateMissionsV2.generate_missions(_params, function(mission_list) {
			_replace_day_items_fn(mission_list)
		})
	}
	
	return rtv
}