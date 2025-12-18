function WeeklyMissionList(_params) {
	var rtv = {}
	
	var _weekly_mission_list = null;
	var _weekly_mission_element_proto = null;
	
	var _weekly_missions = []
	var _render_week_items_fn = null;
	
	rtv.initialize = function() {
		_weekly_mission_list = $("#weekly_mission_section .display_list")
		_weekly_mission_element_proto = $("#weekly_mission_section .display_list_element")
		
		_weekly_mission_element_proto.find(".missiontype").empty();
		$.each(MissionType, function(key, value) {
			_weekly_mission_element_proto.find(".missiontype").append($('<option>', {
				value: value,
				text: key
			}));
		});
		
		_weekly_mission_element_proto.find(".missiondifficulty").empty();
		$.each(Difficulty, function(key, value) {
			_weekly_mission_element_proto.find(".missiondifficulty").append($('<option>', {
				value: value,
				text: key
			}));
		});
		
		_weekly_mission_element_proto.find(".rewardtype").empty();
		$.each(RewardType, function(key, value) {
			_weekly_mission_element_proto.find(".rewardtype").append($('<option>', {
				value: value,
				text: key
			}));
		});
		
		_weekly_mission_element_proto.detach()
		
		$("#weekly_mission_section .random_generate").click(function(){
			rtv.random_generate();
		})
		
		$("#weekly_mission_section .calc_scores").click(function(){
			rtv.calc_scores(function(){
				_render_week_items_fn()
			})
		})

		$("#weekly_mission_section .save").click(function(){
			_params.clearout();
			rtv.save();
		})
	}
	
	rtv.refresh_ui = function() {
		_weekly_mission_list.empty()
		_weekly_missions = []

		SPRequest.get_json("/mission/get?dayid="+_params._selected_day,function(success, str, mission_data) {
			$("#weekly_mission_section .week").text(mission_data.Week)
			_weekly_missions = mission_data.Weekly;
			
			_render_week_items_fn = function() {
				_weekly_mission_list.empty()
				
				_weekly_missions.forEach(function(itr_mission) {
					var itr_element = _weekly_mission_element_proto.clone();
					_weekly_mission_list.append(itr_element)
					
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
						itr_element.find(".rewardtype").val(itr_mission.RewardType)
						itr_element.find(".rewardamount").val(itr_mission.RewardAmount)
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
					add_changed(".rewardtype","RewardType")
					add_changed(".rewardamount","RewardAmount")
					
					render_info();
				}) //use_list.forEach(function(itr_mission) {	
			} //_render_day_items_fn = function() {
			_render_week_items_fn()
		})
	}
	
	rtv.save = function() {
		console.log(_weekly_missions)
		SPRequest.post_json(
			"/mission/weekly/create",
			{
				pw: _params.pw(),
				json: JSON.stringify([{
					Week: _params._selected_week,
					Missions: _weekly_missions
				}])
			},
			function(success, response_text) {
				if (success == true) {
					_params.out("/mission/weekly/create SUCCESS:"+response_text)
				} else {
					_params.out("/mission/weekly/create ERROR:"+response_text);
				}
			}
		);
	}
	
	rtv.random_generate = function() {
		_weekly_missions = []
		function make_mission(type, count, difficulty, targetsong, rewardtype, rewardamount) {
			var missionid = _weekly_missions.length
			return { ID: missionid, Type: type, Difficulty: difficulty, TargetSong: targetsong, Count: count, PlayersRequired: 1, RewardType: rewardtype, RewardAmount: rewardamount }
		}
		_weekly_missions.push(make_mission(
			MissionType.Cheer,
			20,
			Difficulty.Beginner, 
			-1, 
			RewardType.Coins, 
			500
		))
		_weekly_missions.push(make_mission(
			MissionType.StarMachine,
			3,
			Difficulty.Beginner, 
			-1, 
			RewardType.Coins, 
			500
		))
		_weekly_missions.push(make_mission(
			MissionType.NoteMachine,
			20,
			Difficulty.Novice, 
			-1, 
			RewardType.Gems, 
			1
		))
		_weekly_missions.push(make_mission(
			MissionType.UpgradeGear,
			3,
			Difficulty.Novice, 
			-1, 
			RewardType.Stars, 
			2
		))
		_weekly_missions.push(make_mission(
			MissionType.CombineSong,
			1,
			Difficulty.Amateur, 
			-1, 
			RewardType.Stars, 
			2
		))
		
		var set1_songkeys = []
		var set2_songkeys = []
		_params._info_db.all_non_vip_songs().forEach(function(itr){
			if (itr.AudioMod != 1 ) return;
			if (itr.Difficulty > 10 && itr.Difficulty < 21) {
				set1_songkeys.push(itr.SongID)
			}
			if (itr.Difficulty > 18) {
				set2_songkeys.push(itr.SongID)
			}
		})
		
		var mission1_songkey = array_random(set1_songkeys)
		var mission2_songkey = array_random(set2_songkeys)
		while (mission1_songkey == mission2_songkey) {
			mission2_songkey = array_random(set2_songkeys)
		}
		
		_weekly_missions.push(make_mission(
			MissionType.PointTotal,
			1,
			Difficulty.Pro, 
			mission1_songkey, 
			RewardType.Tokens, 
			1
		))
		_weekly_missions.push(make_mission(
			MissionType.PointTotal,
			1,
			Difficulty.Star, 
			mission2_songkey, 
			RewardType.Tokens, 
			1
		))
		
		if (_params.options.SetRewards == false) {
			_weekly_missions.forEach(function(itr_mission){
				itr_mission.RewardType = RewardType.UseRewardDescriptionInfo
				itr_mission.RewardAmount = 0	
			})
		}
		
		if (_params.options.CalcScoreMissions == false) {
			_render_week_items_fn()
		} else {
			rtv.calc_scores(function(){
				_render_week_items_fn()
			})
		}
	}
	
	rtv.calc_scores = function(completed_callback) {
		function query_song_naked_max(tar_key,callback) {
			SPRequest.get_json("/scorestats/get_song_stats", function(success, str, data) {
				callback(tar_key, data.playcount, data.naked_max)
			}, { songid: tar_key })
		}
		
		var request_count = 0
		_weekly_missions.forEach(function(itr){
			if (itr.Type != MissionType.PointTotal) return;
			var gear_mult = 1
			if (itr.Difficulty == Difficulty.Pro) {
				gear_mult = 2
			} else if (itr.Difficulty == Difficulty.Star) {
				gear_mult = 3.5
			}
			request_count++
			
			query_song_naked_max(itr.TargetSong, function(tar_key, playcount, naked_max){
				if (playcount < 25) {
					_params.out("[WARNING] songkey(" + tar_key + ") playcount:" + playcount)
				}
				var val = Math.floor((naked_max * gear_mult) * 4)
				itr.Count = Math.floor(val / 10000) * 10000
				request_count--
				if (request_count == 0) completed_callback()
			})
			
		})
	}
	
	return rtv
}