function DanceList(_params) {
	var rtv = {}

	var _dance_sales_section_list = null;
	var _dance_sales_section_element_proto = null;
	
	var _render_day_items_fn = null;
	var _replace_day_items_fn = null
	var _day_items = null;

	rtv.initialize = function() {
		_dance_sales_section_list = $("#dance_sales_section .display_list")
		_dance_sales_section_element_proto = $("#dance_sales_section .display_list_element")
		_dance_sales_section_element_proto.detach()

		$("#dance_sales_section .random_generate").click(function(){
			rtv.random_generate();
		})

		$("#dance_sales_section .save").click(function(){
			_params.clearout();
			rtv.save();
		})
	}

	rtv.refresh_ui = function() {
		_dance_sales_section_list.empty()
		_day_items = null;

		SPRequest.get_json("/shop/get_dance_sales?dayid="+_params._selected_day,function(success, str, dance_shop_data) {
			$("#dance_sales_section .dayfrom").text(dance_shop_data.SaleDay)

			_day_items = dance_shop_data.AvailableItems;

			_replace_day_items_fn = function(replace_day_items) {
				_day_items = replace_day_items;
				_render_day_items_fn();
			}

			_render_day_items_fn = function() {
				_day_items.sort(function(a,b){ return a.SaleId - b.SaleId})
				
				_dance_sales_section_list.empty()
				_day_items.forEach(function(itr_sale_data, i_sale_data) {
					//{"SaleId":1,"DanceId":40,"PriceType":0,"PriceValue":150}
					var itr_element = _dance_sales_section_element_proto.clone();
					_dance_sales_section_list.append(itr_element)

					var render_info = function() {
						var danceid = itr_sale_data.DanceId
						itr_element.find(".saleid").text(itr_sale_data.SaleId)
						itr_element.find(".danceid").text(danceid)
						itr_element.find(".dancename").val(_params._info_db.dancekey_prop(danceid,"Name"))
						itr_element.find(".rarity").text(_params._info_db.dancekey_prop(danceid,"Rarity"))

						itr_element.find(".price").val(itr_sale_data.PriceValue)
						itr_element.find(".pricetype").val(itr_sale_data.PriceType)
					}

					itr_element.find(".dancename").keypress(function(e){ if(e.which == 13) $(this).blur(); }).autocomplete({
						source: _params._info_db.get_available_dancenames(),
						change: function() {
							var tar_name = itr_element.find(".dancename").val();
							itr_sale_data.DanceId = _params._info_db.dancename_to_danceid(tar_name)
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
					itr_element.find(".remove_element").click(function(){
						_day_items.splice(i_sale_data,1);
						_render_day_items_fn();
					})

					render_info();
				}) // _day_items.forEach
			} // render__day_items = function() {
			_render_day_items_fn();

		});
	}

	rtv.save = function() {
		SPRequest.post_json(
			"/shop/create_dance_sales",
			{
				pw: _params.pw(),
				json: JSON.stringify([{
					SaleDay: _params._selected_day,
					AvailableItems: _day_items
				}])
			},
			function(success, response_text) {
				if (success == true) {
					_params.out("/shop/create_dance_sales SUCCESS:"+response_text)
				} else {
					_params.out("/shop/create_dance_sales ERROR:"+response_text);
				}
			}
		);
	}

	rtv.random_generate = function() {
		var tiers = {
			t1: [], t2: []
		}
		_params._info_db.all_dances().filter(function(dance_data){
			return dance_data.Default == false
		}).forEach(function(dance_data){
			if (dance_data.Rarity == 1) {
				tiers.t1.push(dance_data)
			} else if (dance_data.Rarity == 2) {
				tiers.t2.push(dance_data)
			}
		})
		
		
		var day_items = []
		var add_to_day_items = function(i, tar_item, pricetype, price) {
			day_items.push({
				SaleId: (i+1),
				DanceId: tar_item.DanceId,
				PriceType: pricetype,
				PriceValue: price
			})
		}
		
		var i = 0;
		for (; i < 3; i++) {
			var tar_list = tiers.t1
			var tar_index = Math.floor(Math.random()*tar_list.length)
			var tar_item = tar_list[tar_index]
			tar_list.splice(tar_index, 1)
		
			add_to_day_items(i, tar_item, CurrencyType.Coins, 250)
		}
		for (; i < 5; i++) {
			var tar_list = tiers.t2
			var tar_index = Math.floor(Math.random()*tar_list.length)
			var tar_item = tar_list[tar_index]
			tar_list.splice(tar_index, 1)
			add_to_day_items(i, tar_item, CurrencyType.Coins, 750)
		}
		_replace_day_items_fn(day_items)
	}

	return rtv
}
