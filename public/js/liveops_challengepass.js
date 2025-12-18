function ChallengePassList(_params) {
	var rtv = {}
	
	var _challenge_pass_list = null;
	var _challenge_pass_element_proto = null;
	
	var _challenge_pass_items = []
	var _render_challenge_pass_items_fn = null;
	
	rtv.initialize = function() {
		_challenge_pass_list = $("#challenge_pass_section .display_list")
		_challenge_pass_element_proto = $("#challenge_pass_section .display_list_element")
		_challenge_pass_element_proto.detach()
		
		$("#challenge_pass_section .random_generate").click(function(){
			rtv.random_generate();
		})

		$("#challenge_pass_section .save").click(function(){
			_params.clearout();
			rtv.save();
		})
	}
	
	rtv.refresh_ui = function() {
		_challenge_pass_list.empty()
		_challenge_pass_items = []
		
		SPRequest.get_json("/challengepass/get?dayid="+_params._selected_day,function(success, str, challengepass_data) {
			$("#challenge_pass_section .month").text(_params._selected_month)
			_challenge_pass_items = challengepass_data
			_render_challenge_pass_items_fn = function() {
				_challenge_pass_list.empty()
				_challenge_pass_items.forEach(function(itr_item){
					
					var itr_element = _challenge_pass_element_proto.clone()
					_challenge_pass_list.append(itr_element)
					var render_info = function() {
						itr_element.find(".index").text(itr_item.Index)
						itr_element.find(".pointcount").val(itr_item.PointCount)
						itr_element.find(".rewardtype").val(itr_item.RewardType)
						itr_element.find(".rewardcount").val(itr_item.RewardCount)
						itr_element.find(".rewardid").val(itr_item.RewardID)
						itr_element.find(".viprequired").val(itr_item.VIPRequired ? 1 : 0)
						
						var reward_type = itr_item.RewardType
						var reward_id = itr_item.RewardID
						var reward_id_desc = itr_element.find(".rewardiddesc")
						if (reward_type == 9) { //Songs = 9;
							reward_id_desc.html("Song: " + String(_params._info_db.songkey_prop(reward_id,"Name")) + "<br/>")
						} else if (reward_type == 10) { //Dances = 10;
							reward_id_desc.html("Dance: " + String(_params._info_db.dancekey_prop(reward_id,"Name")) + "<br/>")
						} else if (reward_type == 11) { //Titles = 11;
							reward_id_desc.html("Title ID:" + String(reward_id) + "<br/>")
						} else if (reward_type == 12) { //Gears = 12;
							reward_id_desc.html("Dance: " + String(_params._info_db.equipmentkey_prop(reward_id,"Name")) + "<br/>")
						} else if (reward_type == 13) { //Material = 13;
							reward_id_desc.html("Material: " + String(_params._info_db.materialkey_prop(reward_id,"Name")) + "<br/>")
						} else {
								reward_id_desc.html("")
						}
					}
					
					var add_changed = function(css_str, mission_param, as_bool) {
						itr_element.find(css_str).change(function(){
							if (as_bool) {
								itr_item[mission_param] = parseInt(itr_element.find(css_str).val()) == 1 ? true : false;
							} else {
								itr_item[mission_param] = parseInt(itr_element.find(css_str).val());
							}
							render_info();
						})
					}
					add_changed(".pointcount","PointCount")
					add_changed(".rewardtype","RewardType")
					add_changed(".rewardcount","RewardCount")
					add_changed(".rewardid","RewardID")
					add_changed(".viprequired","VIPRequired", true)
					
					render_info()
					
				}) // _challenge_pass_items.forEach
			} // _render_challenge_pass_items_fn = function()
			_render_challenge_pass_items_fn()
		}) // SPRequest.get_json("/challengepass/get?dayid=
	} // rtv.refresh_ui = function() {
	
	rtv.save = function() {
		console.log(_challenge_pass_items)
		SPRequest.post_json(
			"/challengepass/write",
			{
				pw: _params.pw(),
				json: JSON.stringify([{
					Month: _params._selected_month,
					ChallengePassItems: _challenge_pass_items
				}])
			},
			function(success, response_text) {
				if (success == true) {
					_params.out("/challengepass/write SUCCESS:"+response_text)
				} else {
					_params.out("/challengepass/write ERROR:"+response_text);
				}
			}
		);
	}
	
	rtv.random_generate = function() {
		// Approx 175 points/day max
		/*
		ChallengePassUtils.RewardType = {
			Coins = 0;
			Stars = 1;
			SmallNotes = 2;
			MediumNotes = 3;
			LargeNotes = 4;
			Gems = 5;
			Tokens = 6;
			UpgradeProtects = 7;
			UpgradeBoosts = 8;
			Songs = 9;
			Dances = 10;
			Titles = 11;
			Gears = 12;
		}
		*/
		_challenge_pass_items = [{
			Index : 0,
			PointCount : 50,
			RewardType : 0,//ChallengePassUtils.RewardType.Coins,
			RewardCount : 250,
			RewardID : 0,
			VIPRequired : false,
		},
		{
			Index : 1,
			PointCount : 200,
			RewardType : 1,//ChallengePassUtils.RewardType.Stars,
			RewardCount : 5,
			RewardID : 0,
			VIPRequired : false,
		},
		{
			Index : 2,
			PointCount : 400,
			RewardType : 10,//ChallengePassUtils.RewardType.Dances,
			RewardCount : 1,
			RewardID : 89,
			VIPRequired : false,
		},
		{
			Index : 3,
			PointCount : 650,
			RewardType : 13,//ChallengePassUtils.RewardType.Material,
			RewardCount : 1,
			RewardID : 271,//vipnormal
			VIPRequired : false,
		},
		{
			Index : 4,
			PointCount : 800,
			RewardType : 13, //ChallengePassUtils.RewardType.Material,
			RewardCount : 5,
			RewardID : 168,//gembox
			VIPRequired : true,
		},
		{
			Index : 5,
			PointCount : 1150,
			RewardType : 13,//ChallengePassUtils.RewardType.Material,
			RewardCount : 1,
			RewardID : 272,//viphard
			VIPRequired : true,
		},
		{
			Index : 6,
			PointCount : 1450,
			RewardType : 13,//ChallengePassUtils.RewardType.Material,
			RewardCount : 3,
			RewardID : 199,//Mini2star
			VIPRequired : true,
		},
		{
			Index : 7,
			PointCount : 2000,
			RewardType : 1,//ChallengePassUtils.RewardType.Stars,
			RewardCount : 25,
			RewardID : 1,
			VIPRequired : true,
		},
		{
			Index : 8,
			PointCount : 2500,
			RewardType : 8, //ChallengePassUtils.RewardType.UpgradeBoosts,
			RewardCount : 10,
			RewardID : 1,
			VIPRequired : true,
		},
		{
			Index : 9,
			PointCount : 3500,
			RewardType : 13,//ChallengePassUtils.RewardType.Material,
			RewardCount : 1,
			RewardID : 40,
			VIPRequired : true,
		}]
		_render_challenge_pass_items_fn()
	}
	
	return rtv
}