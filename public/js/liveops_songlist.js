function SongList(_params) {
	var rtv = {}

	var _song_sales_section_list = null;
	var _song_sales_section_element_proto = null;

	var _add_element_fn = null;
	var _render_day_items_fn = null;
	var _replace_day_items_fn = null
	var _day_items = null;
	var _sort_mode = null;
	
	var _song_shop_previous_day_song_set = {}
	var _song_shop_current_day_set = {}

	rtv.get_day_items = function() { return _day_items }
	rtv.add_element = function() { _add_element_fn() }
	rtv.get_previous_day_song_set = function() { return _song_shop_previous_day_song_set }
	rtv.get_current_day_song_set = function() { return _song_shop_current_day_set }
	
	function update_sale_data_with_songpack(itr_sale_data) {
		if (itr_sale_data.SaleComboKey == null) { return }
		if (itr_sale_data.PriceType == CurrencyType.Coins) {
			itr_sale_data.PriceType = CurrencyType.Stars
			itr_sale_data.PriceValue = 10
		}
		
		var pack_normalmod_songkeys = _params._info_db.songpackkey_prop(itr_sale_data.SaleComboKey, "SongKeys").filter(function(itr_songkey) {
			return _params._info_db.songkey_prop(itr_songkey, "AudioMod") == AudioMod.Normal
		})
		if (pack_normalmod_songkeys.length > 0) {
			itr_sale_data.SongKey = array_random(pack_normalmod_songkeys)
		}
	}

	rtv.initialize = function() {
		_song_sales_section_list = $("#song_sales_section .display_list")
		_song_sales_section_element_proto = $("#song_sales_section .display_list_element")
		_song_sales_section_element_proto.detach()

		$("#song_sales_section .sort_mode").change(function(){
			_sort_mode = $("#song_sales_section .sort_mode").val()
			_render_day_items_fn();
		})
		_sort_mode = $("#song_sales_section .sort_mode").val()
		
		$("#song_sales_section .set_songpack").click(function(){
			var available_songpackkeys = _params._info_db.get_available_songpackkeys()
			var tar_sale = {
				SaleId: -1,
				SongKey: 1,
				PriceType: CurrencyType.Coins,
				PriceValue: 0,
				SaleDescription: null,
				SaleComboKey: array_random(available_songpackkeys),
				SaleImage: null
			}
			update_sale_data_with_songpack(tar_sale);
			_day_items.unshift(tar_sale);
			_day_items.forEach(function(itr,i) { itr.SaleId = i+1 })
			_render_day_items_fn();
		})
		
		$("#song_sales_section .add_hardmode").click(function(){
			var first_song = _day_items[0];
			if (first_song == null) {
				return _params.out("add_hardmode no first song")
			}
			var first_song_songkey_prefix = _params._info_db.songkey_prop(first_song.SongKey,"Name").slice(0,-1)
			var tar_songkey = null
			_params._info_db.all_songs().forEach(function(itr_data) {
				if (itr_data.Name.indexOf(first_song_songkey_prefix) != -1 && itr_data.AudioMod == 1) {
					tar_songkey = itr_data.SongID
				}
			})
			if (tar_songkey == null) {
				return _params.out("add_hardmode hardmode not found")
			}
			
			var tar_sale = {
				SaleId: -1,
				SongKey: tar_songkey,
				PriceType: CurrencyType.Stars,
				PriceValue: 5,
				SaleDescription: null,
				SaleComboKey: null,
				SaleImage: null
			}
			_day_items.unshift(tar_sale);
			_day_items.forEach(function(itr,i) { itr.SaleId = i+1 })
			_render_day_items_fn();
		})

		$("#song_sales_section .save").click(function(){
			_params.clearout();
			rtv.save();
		})
	}
	
	rtv.refresh_ui = function() {
		_song_sales_section_list.empty()
		_add_element_fn = null;
		_day_items = null;
		
		_song_shop_previous_day_song_set = {}
		var add_prev_day_request_count = 0
		var add_prev_day_completed_request_count = 0
		function complete_request() {
			add_prev_day_completed_request_count++;
			if (add_prev_day_completed_request_count == add_prev_day_request_count) {
				_params.out("liveops_songlist completed loading previous days(" + Object.keys(_song_shop_previous_day_song_set).length + ")")
			}
		}
		
		function add_song_shop_day_offset_to_set(day) {
			add_prev_day_request_count++;
			SPRequest.get_json("/shop/get_sales?dayid="+(day), function(success, str, song_shop_data) {
				song_shop_data.AvailableItems.forEach(function(itr_sale_data){
					if (itr_sale_data.SaleComboKey == null) {
						_song_shop_previous_day_song_set[itr_sale_data.SongKey] = true
					}
				})
				complete_request()
			})
			
			add_prev_day_request_count++;
			SPRequest.get_json("/mission/get?dayid="+(day),function(success, str, mission_data) {
				mission_data.Daily.forEach(function(itr_mission_data) {
					if (itr_mission_data.TargetSong != -1) {
						_song_shop_previous_day_song_set[itr_mission_data.TargetSong] = true
					}
				})
				complete_request()
			})
		}
		add_song_shop_day_offset_to_set(_params._selected_day-1)
		add_song_shop_day_offset_to_set(_params._selected_day-2)
		add_song_shop_day_offset_to_set(_params._selected_day-3)
		
		function refresh_song_shop_current_day_set() {
			_song_shop_current_day_set = {}
			if (_day_items == null) { return }
			_day_items.forEach(function(itr_sale_data){
				if (itr_sale_data.SaleComboKey == null) {
					_params._info_db.songkey_all_modes_list(itr_sale_data.SongKey).forEach(function(itr_songkey){
						_song_shop_current_day_set[itr_songkey] = true
					})
				}
			})
		}
		refresh_song_shop_current_day_set()
		
		SPRequest.get_json("/shop/get_sales?dayid="+_params._selected_day, function(success, str, song_shop_data) {
			$("#song_sales_section .dayfrom").text(song_shop_data.SaleDay)

			_day_items = song_shop_data.AvailableItems;
			refresh_song_shop_current_day_set()
			
			_add_element_fn = function() {
				var saleid = 1;
				while (_day_items.reduce(function(cur,val){ return cur && (val.SaleId != saleid) }, true) != true) {
					saleid++;
				}
				_day_items.push({ SaleId: saleid, SongKey: 1, SaleDescription: null, PriceType: 0, PriceValue: 20, SaleComboKey: null, SaleImage: null})
				_render_day_items_fn();
			}

			_replace_day_items_fn = function(replace_day_items) {
				_day_items = replace_day_items;
				refresh_song_shop_current_day_set()
				_render_day_items_fn();
			}

			_render_day_items_fn = function() {
				if (_sort_mode == "saleid") {
					_day_items.sort(function(a,b){ return a.SaleId - b.SaleId})
				} else if (_sort_mode == "name") {
					_day_items.sort(function(a,b){
						return _params._info_db.songkey_prop(a.SongKey,"Name").localeCompare(_params._info_db.songkey_prop(b.SongKey,"Name"));
					})
				} else {
					_day_items.sort(function(a,b){
						return _params._info_db.songkey_prop(a.SongKey,"Difficulty") - _params._info_db.songkey_prop(b.SongKey,"Difficulty");
					})
				}
				_song_sales_section_list.empty()
				_day_items.forEach(function(itr_sale_data, i_sale_data) {
					//{ SaleId: 1, SongKey: 58, SaleDescription: null, PriceType: 0, PriceValue: 175, SaleComboKey: null, SaleImage: null }
					var itr_element = _song_sales_section_element_proto.clone();
					_song_sales_section_list.append(itr_element)

					var render_info = function() {
						var song_key = itr_sale_data.SongKey
						itr_element.find(".saleid").text(itr_sale_data.SaleId)
						itr_element.find(".songkey").text(song_key)
						itr_element.find(".difficulty").text(_params._info_db.songkey_prop(song_key,"Difficulty"))
						itr_element.find(".songname").val(_params._info_db.songkey_prop(song_key,"Name"))

						itr_element.find(".price").val(itr_sale_data.PriceValue)
						itr_element.find(".pricetype").val(itr_sale_data.PriceType)
						
						if (itr_sale_data.SaleComboKey != null) {
							itr_element.find(".songpackname").val(_params._info_db.songpackkey_prop(itr_sale_data.SaleComboKey, "Name"))
							itr_element.find(".salecombokey_display").text("SongPackID:" + itr_sale_data.SaleComboKey)
						} else {
							itr_element.find(".salecombokey_display").text("")
						}
					}

					itr_element.find(".songname").keypress(function(e){ if(e.which == 13) $(this).blur(); }).autocomplete({
						source: _params._info_db.get_available_songnames(),
						change: function() {
							var tar_name = itr_element.find(".songname").val();
							itr_sale_data.SongKey = _params._info_db.songname_to_songkey(tar_name)
							render_info();
						}
					})
					itr_element.find(".price").change(function(){
						itr_sale_data.PriceValue = parseInt(itr_element.find(".price").val())
						render_info();
					})
					itr_element.find(".pricetype").change(function(){
						itr_sale_data.PriceType = parseInt(itr_element.find(".pricetype").val());
						render_info();
					})
					itr_element.find(".songpackname").keypress(function(e){ if(e.which == 13) $(this).blur(); }).autocomplete({
						source: _params._info_db.get_all_songpacknames(),
						change: function() {
							var tar_name = itr_element.find(".songpackname").val();
							itr_sale_data.SaleComboKey = _params._info_db.songpackname_to_songpackid(tar_name);
							if (itr_sale_data.SaleComboKey != null) {
								update_sale_data_with_songpack(itr_sale_data);
							}
							render_info();
						}
					})
					render_info();
				}) // _day_items.forEach
			} // render__day_items = function() {
			_render_day_items_fn();

		});
	}


	rtv.save = function() {
		SPRequest.post_json(
			"/shop/create_sales",
			{
				pw: _params.pw(),
				json: JSON.stringify([{
					SaleDay: _params._selected_day,
					AvailableItems: _day_items
				}])
			},
			function(success, response_text) {
				if (success == true) {
					_params.out("/shop/create_sales SUCCESS:"+response_text)
				} else {
					_params.out("/shop/create_sales ERROR:"+response_text);
				}
			}
		);
	}
	
	rtv.random_generate = function() {
		var tiers = {
			t1: [], t2: [], t3: [], t4: []
		}
		_params._info_db.all_non_vip_songs().filter(function(song_data){
			return song_data.Priority >= 2 && song_data.AudioMod == 0 && song_data.Difficulty > 0 && _song_shop_previous_day_song_set[song_data.SongID] == null
		}).forEach(function(song_data){
			if (song_data.Difficulty <= 11) {
				tiers.t1.push(song_data.SongID)
			} else if (song_data.Difficulty <= 16) {
				tiers.t2.push(song_data.SongID)
			} else if (song_data.Difficulty <= 21) {
				tiers.t3.push(song_data.SongID)
			} else {
				tiers.t4.push(song_data.SongID)
			}
		})
		
		util.shuffle_array(tiers.t1)
		util.shuffle_array(tiers.t2)
		util.shuffle_array(tiers.t3)
		util.shuffle_array(tiers.t4)
		
		var day_items = []
		var allocid = 1
		var push_day_item_price = function(songid, price) {
			day_items.push({
				SaleId: allocid++,
				SongKey: songid,
				PriceType: CurrencyType.Coins,
				PriceValue: price,
				SaleDescription: null,
				SaleComboKey: null,
				SaleImage: null
			})
		}
		
		Array.from(Array(5)).forEach(function(_,i){
			push_day_item_price(tiers.t1[i], 25)
		})
		Array.from(Array(5)).forEach(function(_,i){
			push_day_item_price(tiers.t2[i], 50)
		})
		Array.from(Array(5)).forEach(function(_,i){
			push_day_item_price(tiers.t3[i], 100)
		})
		Array.from(Array(4)).forEach(function(_,i){
			push_day_item_price(tiers.t4[i], 200)
		})
		
		day_items.sort(function(a,b){
			return _params._info_db.songkey_prop(a.SongKey, "Difficulty") - _params._info_db.songkey_prop(b.SongKey, "Difficulty")
		})
		day_items.forEach(function(itr,i) { itr.SaleId = i+1 })
		
		_replace_day_items_fn(day_items)
	}

	return rtv
}
