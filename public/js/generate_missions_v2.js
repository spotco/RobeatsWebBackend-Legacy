var GenerateMissionsV2 = {}

GenerateMissionsV2.debug_songkey_list = function(prefix, list) {
	var msg = prefix + "(" + list.length + ")" + "["
	list.forEach(function(itr_songkey) {
		msg += _params._info_db.songkey_prop(itr_songkey, "Name") + "(" + _params._info_db.songkey_prop(itr_songkey, "Difficulty") + "),"
	})
	msg += "]"
	_params.out(msg)
	return msg
}

GenerateMissionsV2.get_available_songkeylist = function(_params, generate_state) {
	var rtv = []
	function add_songkey(itr_songkey) {
		if (_params._info_db.songkey_prop(itr_songkey, "VIP") != true && _params._info_db.songkey_prop(itr_songkey, "Priority") >= 2) {
			array_insert_unique(rtv, itr_songkey)
		}
	}
	
	_params._songlist.get_day_items().forEach(function(itr) {
		if (itr.SaleComboKey == null) {
			_params._info_db.songkey_all_modes_list(itr.SongKey).forEach(function(itr_songkey){
				if (_params._songlist.get_previous_day_song_set()[itr_songkey] != true) {
					add_songkey(itr_songkey)
				}
			})
		}
	})
	
	if (_params.options.MissionGenIncludeArtistEvent == true) {
		_params._dayeventlist.get_day_items().forEach(function(itr_day_item){
			if (itr_day_item.Param1 == DayEventType.ArtistEvent) {
				_params._info_db.artisteventkey_prop(itr_day_item.Param2, "SongKeys").forEach(function(itr_songkey){
					if (_params._songlist.get_previous_day_song_set()[itr_songkey] != true) {
						add_songkey(itr_songkey)
					}
				})
			}
		})
	}
	
	var existing_available_songkey_set = {}
	rtv.forEach(function(itr_songkey){ existing_available_songkey_set[itr_songkey] = true })
	
	var random_easy_difficulty_group_1_songkeys = []
	var random_easy_difficulty_group_2_songkeys = []
	var random_easy_difficulty_group_3_songkeys = []
	_params._info_db.all_songs().forEach(function(itr_song_data){
		var itr_songkey = itr_song_data.SongID
		if (itr_song_data.AudioMod == AudioMod.Easy && existing_available_songkey_set[itr_songkey] == null && _params._songlist.get_previous_day_song_set()[itr_songkey] != true) {
			var difficulty = itr_song_data.Difficulty
			if (difficulty <= 4) {
				random_easy_difficulty_group_1_songkeys.push(itr_songkey)
			} else if (difficulty <= 7) {
				random_easy_difficulty_group_2_songkeys.push(itr_songkey)
			} else {
				random_easy_difficulty_group_3_songkeys.push(itr_songkey)
			}
		}
	})
	
	function add_additional_random_easy_songs_to_set(set_to_add_to) {
		function add_from_group(group) {
			if (group.length > 0) {
				var selected_songkey = array_random(group)	
				array_remove(group, selected_songkey)
				set_to_add_to[selected_songkey] = true
				add_songkey(selected_songkey)
			}
		}
		add_from_group(random_easy_difficulty_group_1_songkeys)
		add_from_group(random_easy_difficulty_group_2_songkeys)
		add_from_group(random_easy_difficulty_group_3_songkeys)
	}
	
	add_additional_random_easy_songs_to_set(generate_state.RandomAdditionalEasySet1)
	add_additional_random_easy_songs_to_set(generate_state.RandomAdditionalEasySet2)
	add_additional_random_easy_songs_to_set(generate_state.RandomAdditionalEasySet3)
	
	return rtv
}

var _gen_criteria_key_to_fn = {}

var Criteria = {
	UnusedSong: function(_params, generate_state, itr_key) {
		return array_contains(generate_state.UsedList, itr_key) != true
	},
	NormalAndEasyOnly: function(_params, generate_state, itr_key) {
		var audiomod = _params._info_db.songkey_prop(itr_key, "AudioMod")
		var day_event_song_set = {}
		_params._dayeventlist.get_day_items().forEach(function(itr_day_item){
			if (itr_day_item.Param1 == DayEventType.ArtistEvent) {
				_params._info_db.artisteventkey_prop(itr_day_item.Param2, "SongKeys").forEach(function(itr_songkey){
					day_event_song_set[itr_songkey] = true
				})
			}
		})
		if (audiomod == AudioMod.Normal) {
			return _params._songlist.get_current_day_song_set()[itr_key] != null || day_event_song_set[itr_key] != null
		} else if (audiomod == AudioMod.Easy) {
			return true
		} else {
			return false
		}
	},
	DifficultyLessThan: function(difficulty_max) {
		var key = String.format("DifficultyLessThan({0})", difficulty_max)
		if (_gen_criteria_key_to_fn[key] == null) {
			_gen_criteria_key_to_fn[key] = function(_params, generate_state, itr_key) {
				return _params._info_db.songkey_prop(itr_key, "Difficulty") < difficulty_max
			}
		}
		return _gen_criteria_key_to_fn[key]
	},
	DifficultyGreaterThan: function(difficulty_min) {
		var key = String.format("DifficultyGreaterThan({0})", difficulty_min)
		if (_gen_criteria_key_to_fn[key] == null) {
			_gen_criteria_key_to_fn[key] = function(_params, generate_state, itr_key) {
				return _params._info_db.songkey_prop(itr_key, "Difficulty") > difficulty_min
			}
		}
		return _gen_criteria_key_to_fn[key]
	},
	PreferToUseNormalModesFirst: function(_params, generate_state, itr_key) {
		return _params._info_db.songkey_prop(itr_key, "AudioMod") == AudioMod.Normal
	},
	PreferToUseEasyModesFirst: function(_params, generate_state, itr_key) {
		return _params._info_db.songkey_prop(itr_key, "AudioMod") == AudioMod.Easy
	},
	RemoveAnyModeUsed: function(_params, generate_state, itr_key) {
		if (generate_state.AnyModeUsedSet[itr_key] != null) { return false }
		return true
	},
	ExcludeRandomAdditionalEasySet1: function(_params, generate_state, itr_key) {
		if (generate_state.RandomAdditionalEasySet1[itr_key] != null) { return false }
		return true
	},
	ExcludeRandomAdditionalEasySet2: function(_params, generate_state, itr_key) {
		if (generate_state.RandomAdditionalEasySet2[itr_key] != null) { return false }
		return true
	},
	ExcludeRandomAdditionalEasySet3: function(_params, generate_state, itr_key) {
		if (generate_state.RandomAdditionalEasySet3[itr_key] != null) { return false }
		return true
	},
}

GenerateMissionsV2.criteria_to_name = function(criteria){
	var rtv = null
	Object.keys(Criteria).forEach(function(itr_criteria_name){
		if (Criteria[itr_criteria_name] == criteria) {
			rtv = itr_criteria_name
		}
	})
	if (rtv == null) {
		Object.keys(_gen_criteria_key_to_fn).forEach(function(itr_criteria_name){
			if (_gen_criteria_key_to_fn[itr_criteria_name] == criteria) {
				rtv = itr_criteria_name
			}
		})
	}
	if (rtv == null) {
		rtv = "?"
	}
	return rtv
}

GenerateMissionsV2.get_candidate_songkeys = function(_params, generate_state, min_candidate_count, conditions_list) {
	while (conditions_list.length > 0) {
		var test_list = generate_state.AllList.filter(function(itr_key) {
			for (var i = 0; i < conditions_list.length; i++) {
				if (conditions_list[i](_params, generate_state, itr_key) != true) {
					return false
				}
			}			
			return true
		})
		
		var conditions_name_list = []
		for (var i = 0; i < conditions_list.length; i++) {
			conditions_name_list.push(GenerateMissionsV2.criteria_to_name(conditions_list[i]))
		}
		
		if (test_list.length >= min_candidate_count) {
			return test_list
		}
		
		_params.out(String.format("\tretry conditions_list({0})", conditions_name_list))
		_params.out(String.format("\t\tcandidate_count[{0}] min({1})", test_list.length, min_candidate_count))
		GenerateMissionsV2.debug_songkey_list("\t\t", test_list)
		
		conditions_list.pop()
	}
	return generate_state.AllList
}

GenerateMissionsV2.select_song_from_candidate_songkeys = function(_params, generate_state, candidate_songkeys) {
	if (candidate_songkeys.length == 0) {
		var errmsg = "GenerateMissionsV2.select_song_from_candidate_songkeys candidate_songkeys.length 0"
		_params.out(errmsg)
		throw(errmsg)
	}
	var selected_songkey = array_random(candidate_songkeys)	
	array_remove(candidate_songkeys, selected_songkey)
	array_insert_unique(generate_state.UsedList, selected_songkey)
	_params._info_db.songkey_all_modes_list(selected_songkey).forEach(function(itr_songkey){
		generate_state.AnyModeUsedSet[itr_songkey] = true
	})
	return selected_songkey
}

GenerateMissionsV2.make_mission = function(generate_state, difficulty, targetsong) {
	return { ID: generate_state.MissionIDAlloc++, Type: 0, Difficulty: difficulty, TargetSong: targetsong, Count: 1, PlayersRequired: 1, RewardType: 0, RewardAmount: 0 }
}
GenerateMissionsV2.mission_set_players_required = function(mission, players_required) { mission.PlayersRequired = players_required }
GenerateMissionsV2.mission_set_reward = function(mission, rewardtype, rewardamount) { mission.RewardType = rewardtype; mission.RewardAmount = rewardamount; }
GenerateMissionsV2.mission_set_count = function(mission, count) { mission.Count = count }
GenerateMissionsV2.mission_set_type = function(mission, mission_type) { mission.Type = mission_type }
GenerateMissionsV2.set_rank_mission = function(generate_state, mission, rank) {
	if (_params.options.CalcScoreMissions == false) {
		GenerateMissionsV2.mission_set_type(mission, MissionType.Rank)
		GenerateMissionsV2.mission_set_count(mission, 1)
		return
	}
	
	GenerateMissionsV2.mission_set_type(mission, MissionType.Rank)
	GenerateMissionsV2.mission_set_count(mission, rank)
}

GenerateMissionsV2.candidate_songkeys_generate_up_to_max_missions = function(tar_mission_difficulty, generate_state, candidate_songkeys, max_missions, no_miss_mission_count) {
	if (no_miss_mission_count == null) {
		no_miss_mission_count = 0
	}
	
	var mission_songkeys = []
	while (candidate_songkeys.length > 0) {
		if (mission_songkeys.length >= max_missions) {
			break
		}
		mission_songkeys.push(GenerateMissionsV2.select_song_from_candidate_songkeys(_params, generate_state, candidate_songkeys))
	}
	
	var no_miss_mission_songkeys = []
	while (no_miss_mission_count > 0 ) {
		var itr_songkey = mission_songkeys.pop()
		no_miss_mission_songkeys.push(itr_songkey)
		no_miss_mission_count--;
	}
	
	mission_songkeys.sort(function(a,b){
		return _params._info_db.songkey_prop(a, "Difficulty") - _params._info_db.songkey_prop(b, "Difficulty")
	})
	mission_songkeys.forEach(function(songkey){
		var mission = GenerateMissionsV2.make_mission(generate_state, tar_mission_difficulty, songkey)
		GenerateMissionsV2.set_rank_mission(generate_state, mission, Rank.C)
		GenerateMissionsV2.mission_set_players_required(mission, 1)
		GenerateMissionsV2.mission_set_reward(mission, RewardType.Coins, 1)
		generate_state.GeneratedMissionList.push(mission)
	})
	
	no_miss_mission_songkeys.forEach(function(songkey){
		var mission = GenerateMissionsV2.make_mission(generate_state, tar_mission_difficulty, itr_songkey)
		GenerateMissionsV2.mission_set_type(mission, MissionType.NoMiss)
		GenerateMissionsV2.mission_set_players_required(mission, 1)
		GenerateMissionsV2.mission_set_reward(mission, RewardType.Coins, 1)
		generate_state.GeneratedMissionList.push(mission)	
		
		mission_songkeys.push(songkey)
	})
	
	return mission_songkeys
}

GenerateMissionsV2.make_beginner_missions = function(_params, generate_state) {
	var beginner_candidate_songkeys = GenerateMissionsV2.get_candidate_songkeys(
		_params,
		generate_state,
		3,
		[
			Criteria.UnusedSong, 
			Criteria.NormalAndEasyOnly, 
			Criteria.DifficultyLessThan(7), 
			Criteria.PreferToUseEasyModesFirst,
			Criteria.DifficultyLessThan(6),
			Criteria.DifficultyLessThan(5), 
			Criteria.RemoveAnyModeUsed,
			Criteria.ExcludeRandomAdditionalEasySet1,
			Criteria.ExcludeRandomAdditionalEasySet2,
			Criteria.ExcludeRandomAdditionalEasySet3,
		],
	)
	GenerateMissionsV2.debug_songkey_list("BeginnerCandidates", beginner_candidate_songkeys)
	
	{
		var mission = GenerateMissionsV2.make_mission(generate_state, Difficulty.Beginner, -1)
		GenerateMissionsV2.mission_set_type(mission, MissionType.CompleteMatch)
		GenerateMissionsV2.mission_set_reward(mission, RewardType.Stars, 1)
		GenerateMissionsV2.mission_set_players_required(mission, 1)
		GenerateMissionsV2.mission_set_count(mission, 1)
		generate_state.GeneratedMissionList.push(mission)
	}
	var song_mission_keys = GenerateMissionsV2.candidate_songkeys_generate_up_to_max_missions(Difficulty.Beginner, generate_state, beginner_candidate_songkeys, 4)
	return song_mission_keys.length
}

GenerateMissionsV2.make_novice_missions = function(_params, generate_state) {
	var novice_candidate_songkeys = GenerateMissionsV2.get_candidate_songkeys(
		_params,
		generate_state,
		3,
		[
			Criteria.UnusedSong, 
			Criteria.NormalAndEasyOnly,
			Criteria.DifficultyLessThan(12), 
			Criteria.DifficultyGreaterThan(3),
			Criteria.PreferToUseEasyModesFirst,
			Criteria.DifficultyLessThan(11), 
			Criteria.DifficultyLessThan(10),
			Criteria.RemoveAnyModeUsed,
			Criteria.ExcludeRandomAdditionalEasySet1,
			Criteria.ExcludeRandomAdditionalEasySet2,
			Criteria.ExcludeRandomAdditionalEasySet3,
		],
	)
	GenerateMissionsV2.debug_songkey_list("NoviceCandidates", novice_candidate_songkeys)
	
	{
		var mission = GenerateMissionsV2.make_mission(generate_state, Difficulty.Novice, -1)
		GenerateMissionsV2.mission_set_type(mission, MissionType.CompleteMatch)
		GenerateMissionsV2.mission_set_reward(mission, RewardType.Stars, 1)
		GenerateMissionsV2.mission_set_players_required(mission, 1)
		GenerateMissionsV2.mission_set_count(mission, 5)
		generate_state.GeneratedMissionList.push(mission)
	}
	{
		var mission = GenerateMissionsV2.make_mission(generate_state, Difficulty.Novice, -1)
		GenerateMissionsV2.mission_set_type(mission, MissionType.CompleteMatch)
		GenerateMissionsV2.mission_set_reward(mission, RewardType.Stars, 1) // This reward will be overwritten by MissionServerPreprocess (Replaced with MissionMPRewardFlag.Flag.MissionMPReward1)
		GenerateMissionsV2.mission_set_players_required(mission, 3)
		GenerateMissionsV2.mission_set_count(mission, 1)
		generate_state.GeneratedMissionList.push(mission)
	}
	{
		var mission = GenerateMissionsV2.make_mission(generate_state, Difficulty.Novice, -1)
		GenerateMissionsV2.mission_set_type(mission, MissionType.LikeCustomMap)
		GenerateMissionsV2.mission_set_reward(mission, RewardType.UseRewardDescriptionInfo, 1) 
		GenerateMissionsV2.mission_set_players_required(mission, 1)
		GenerateMissionsV2.mission_set_count(mission, 1)
		generate_state.GeneratedMissionList.push(mission)
	}
	var song_mission_keys = GenerateMissionsV2.candidate_songkeys_generate_up_to_max_missions(Difficulty.Novice, generate_state, novice_candidate_songkeys, 4)
	return song_mission_keys.length
}

GenerateMissionsV2.make_amateur_missions = function(_params, generate_state) {
	var amateur_candidate_songkeys = GenerateMissionsV2.get_candidate_songkeys(
		_params,
		generate_state,
		4,
		[
			Criteria.UnusedSong, 
			Criteria.NormalAndEasyOnly,
			Criteria.DifficultyLessThan(19),
			Criteria.DifficultyLessThan(18),
			Criteria.DifficultyLessThan(17),
			Criteria.DifficultyLessThan(16),
			Criteria.DifficultyGreaterThan(8),
			Criteria.DifficultyGreaterThan(9),
			Criteria.RemoveAnyModeUsed,
			Criteria.ExcludeRandomAdditionalEasySet1,
			Criteria.ExcludeRandomAdditionalEasySet2,
			Criteria.ExcludeRandomAdditionalEasySet3,
		],
	)
	GenerateMissionsV2.debug_songkey_list("AmateurCandidates", amateur_candidate_songkeys)
	
	{
		var mission = GenerateMissionsV2.make_mission(generate_state, Difficulty.Amateur, -1)
		GenerateMissionsV2.mission_set_type(mission, MissionType.CompleteMatch)
		GenerateMissionsV2.mission_set_reward(mission, RewardType.Stars, 2)
		GenerateMissionsV2.mission_set_players_required(mission, 1)
		GenerateMissionsV2.mission_set_count(mission, 10)
		generate_state.GeneratedMissionList.push(mission)
	}
	{
		var mission = GenerateMissionsV2.make_mission(generate_state, Difficulty.Amateur, -1)
		GenerateMissionsV2.mission_set_type(mission, MissionType.CompleteMatch)
		GenerateMissionsV2.mission_set_reward(mission, RewardType.Stars, 1) // This reward will be overwritten by MissionServerPreprocess (Replaced with MissionMPRewardFlag.Flag.MissionMPReward1)
		GenerateMissionsV2.mission_set_players_required(mission, 3)
		GenerateMissionsV2.mission_set_count(mission, 5)
		generate_state.GeneratedMissionList.push(mission)
	}
	{
		var mission = GenerateMissionsV2.make_mission(generate_state, Difficulty.Amateur, -1)
		GenerateMissionsV2.mission_set_type(mission, MissionType.LikeCustomMap)
		GenerateMissionsV2.mission_set_reward(mission, RewardType.UseRewardDescriptionInfo, 1) 
		GenerateMissionsV2.mission_set_players_required(mission, 1)
		GenerateMissionsV2.mission_set_count(mission, 5)
		generate_state.GeneratedMissionList.push(mission)
	}
	var song_mission_keys = GenerateMissionsV2.candidate_songkeys_generate_up_to_max_missions(Difficulty.Amateur, generate_state, amateur_candidate_songkeys, 8, 1)
	return song_mission_keys.length
}

GenerateMissionsV2.make_pro_missions = function(_params, generate_state) {
	var pro_candidate_songkeys = GenerateMissionsV2.get_candidate_songkeys(
		_params,
		generate_state,
		4,
		[
			Criteria.UnusedSong, 
			Criteria.ExcludeRandomAdditionalEasySet1,
			Criteria.ExcludeRandomAdditionalEasySet2,
			Criteria.ExcludeRandomAdditionalEasySet3,
			Criteria.DifficultyLessThan(24),
			Criteria.DifficultyLessThan(23),
			Criteria.DifficultyLessThan(22),
			Criteria.DifficultyGreaterThan(16),
			Criteria.DifficultyGreaterThan(15),
		],
	)
	GenerateMissionsV2.debug_songkey_list("ProCandidates", pro_candidate_songkeys)
	
	{
		var mission = GenerateMissionsV2.make_mission(generate_state, Difficulty.Pro, -1)
		GenerateMissionsV2.mission_set_type(mission, MissionType.CompleteMatch)
		GenerateMissionsV2.mission_set_reward(mission, RewardType.Stars, 2) // This reward will be overwritten by MissionServerPreprocess (Replaced with MissionMPRewardFlag.Flag.MissionMPReward1)
		GenerateMissionsV2.mission_set_players_required(mission, 3)
		GenerateMissionsV2.mission_set_count(mission, 10)
		generate_state.GeneratedMissionList.push(mission)
	}
	{
		var mission = GenerateMissionsV2.make_mission(generate_state, Difficulty.Pro, -1)
		GenerateMissionsV2.mission_set_type(mission, MissionType.LikeCustomMap)
		GenerateMissionsV2.mission_set_reward(mission, RewardType.UseRewardDescriptionInfo, 1) 
		GenerateMissionsV2.mission_set_players_required(mission, 1)
		GenerateMissionsV2.mission_set_count(mission, 10)
		generate_state.GeneratedMissionList.push(mission)
	}
	var song_mission_keys = GenerateMissionsV2.candidate_songkeys_generate_up_to_max_missions(Difficulty.Pro, generate_state, pro_candidate_songkeys, 8, 1)
	return song_mission_keys.length
}

GenerateMissionsV2.make_star_missions = function(_params, generate_state) {
	var star_candidate_songkeys = GenerateMissionsV2.get_candidate_songkeys(
		_params,
		generate_state,
		4,
		[
			Criteria.UnusedSong, 
			Criteria.ExcludeRandomAdditionalEasySet1,
			Criteria.ExcludeRandomAdditionalEasySet2,
			Criteria.ExcludeRandomAdditionalEasySet3,
			Criteria.DifficultyGreaterThan(17),
			Criteria.DifficultyGreaterThan(18),
			Criteria.DifficultyGreaterThan(19),
		],
	)
	GenerateMissionsV2.debug_songkey_list("StarCandidates", star_candidate_songkeys)
	
	var song_mission_keys = GenerateMissionsV2.candidate_songkeys_generate_up_to_max_missions(Difficulty.Star, generate_state, star_candidate_songkeys, 8, 1)
	return song_mission_keys.length
}

GenerateMissionsV2.generate_missions = function(_params, finished_callback) {
	_params.clearout()
	var generate_state = { 
		AllList: [],
		UsedList: [],
		MissionIDAlloc: 1,
		GeneratedMissionList: [],
		AnyModeUsedSet: {},
		RandomAdditionalEasySet1: {},
		RandomAdditionalEasySet2: {},
		RandomAdditionalEasySet3: {},
	}
	generate_state.AllList = GenerateMissionsV2.get_available_songkeylist(_params, generate_state)
	
	var ct_beginner = GenerateMissionsV2.make_beginner_missions(_params, generate_state)
	var ct_novice = GenerateMissionsV2.make_novice_missions(_params, generate_state)
	var ct_amateur = GenerateMissionsV2.make_amateur_missions(_params, generate_state)
	var ct_pro = GenerateMissionsV2.make_pro_missions(_params, generate_state)
	var ct_star = GenerateMissionsV2.make_star_missions(_params, generate_state)
	
	
	if (_params.options.SetRewards == false) {
		generate_state.GeneratedMissionList.forEach(function(itr_mission){
			itr_mission.RewardType = RewardType.UseRewardDescriptionInfo
			itr_mission.RewardAmount = 0	
		})
	}
	
	_params.out(String.format("Missions Generated:\n\tBeginner: {0}\n\tNovice: {1}\n\tAmateur: {2}\n\tPro: {3}\n\tStar: {4}",
		ct_beginner,
		ct_novice,
		ct_amateur,
		ct_pro,
		ct_star
	))
	finished_callback(generate_state.GeneratedMissionList)
}