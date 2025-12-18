function GearList(_params) {
	var rtv = {}

	var _gear_sales_section_list = null;
	var _gear_sales_section_element_proto = null;

	var _add_element_fn = null;
	var _render_day_items_fn = null;
	var _replace_day_items_fn = null
	var _day_items = null;
	var _sort_mode = null;

	var AVATAR_SLOT_TO_NAME = {
		1: "Shirt",
		2: "Pants",
		3: "Hat",
		4: "Face",
		5: "Neck",
		6: "Back"
	}

	rtv.initialize = function() {
		_gear_sales_section_list = $("#gear_sales_section .display_list")
		_gear_sales_section_element_proto = $("#gear_sales_section .display_list_element")
		_gear_sales_section_element_proto.detach()

		$("#gear_sales_section .add_element").click(function(){
			_add_element_fn();
		})
		
		$("#gear_sales_section .random_generate").click(function(){
      rtv.random_generate();
    })

		$("#gear_sales_section .sort_mode").change(function(){
			_sort_mode = $("#gear_sales_section .sort_mode").val()
			_render_day_items_fn();
		})
		_sort_mode = $("#gear_sales_section .sort_mode").val()

		$("#gear_sales_section .save").click(function(){
			_params.clearout();
			rtv.save();
		})
	}
	
	function blueprint_material_id_to_equipment_id(material_id) {
		if (_params._info_db.contains_material(material_id) && _params._info_db.materialkey_prop(material_id, "MaterialType") == MaterialType.Blueprint) {
			var test_equipment_id = material_id + 14
			if (_params._info_db.contains_equipment(test_equipment_id) && _params._info_db.equipmentkey_prop(test_equipment_id, "Craftable") == true) {
				return test_equipment_id
			}
		}
		return -1
	}

	rtv.refresh_ui = function() {
		_gear_sales_section_list.empty()
		_day_items = null;

		SPRequest.get_json("/shop/get_gear_sales?dayid="+_params._selected_day,function(success, str, gear_shop_data) {
			$("#gear_sales_section .dayfrom").text(gear_shop_data.SaleDay)

			_day_items = gear_shop_data.AvailableItems;

			_add_element_fn = function() {
				var saleid = 1;
				while (_day_items.reduce(function(cur,val){ return cur && (val.SaleId != saleid) }, true) != true) {
					saleid++;
				}
				_day_items.push({ SaleId: saleid, EquipmentID: 10, PriceType: 0, PriceValue: 150, MaterialID: -1})
				_render_day_items_fn();
			}

			_replace_day_items_fn = function(replace_day_items) {
				_day_items = replace_day_items;
				_render_day_items_fn();
			}

			_render_day_items_fn = function() {
				if (_sort_mode == "saleid") {
					_day_items.sort(function(a,b){ return a.SaleId - b.SaleId})
				} else if (_sort_mode == "name") {
					_day_items.sort(function(a,b){
						return _params._info_db.equipmentkey_prop(a.EquipmentID,"Name").localeCompare(_params._info_db.equipmentkey_prop(b.EquipmentID,"Name"));
					})
				} else {
					_day_items.sort(function(a,b){
						return _params._info_db.equipmentkey_prop(a.EquipmentID,"Tier") - _params._info_db.equipmentkey_prop(b.EquipmentID,"Tier");
					})
				}
				_gear_sales_section_list.empty()
				_day_items.forEach(function(itr_sale_data, i_sale_data) {
					//{"SaleId":1,"EquipmentID":40,"PriceType":0,"PriceValue":150,"MaterialID":-1}
					var itr_element = _gear_sales_section_element_proto.clone();
					_gear_sales_section_list.append(itr_element)

					var render_info = function() {
						var equipmentid = itr_sale_data.EquipmentID
						itr_element.find(".saleid").text(itr_sale_data.SaleId)
						itr_element.find(".equipmentid").text(equipmentid)
						itr_element.find(".equipmentname").val(_params._info_db.equipmentkey_prop(equipmentid,"Name"))
						itr_element.find(".tier").text(_params._info_db.equipmentkey_prop(equipmentid,"Tier"))
						itr_element.find(".slot").text(AVATAR_SLOT_TO_NAME[_params._info_db.equipmentkey_prop(equipmentid,"Slot")])

						itr_element.find(".price").val(itr_sale_data.PriceValue)
						itr_element.find(".pricetype").val(itr_sale_data.PriceType)
						itr_element.find(".material_id").val(itr_sale_data.MaterialID)
						if (_params._info_db.contains_material(itr_sale_data.MaterialID)) {
							itr_element.find(".material_info").html(String.format("MaterialName({0}) Blueprint({1}) Tier({2})<br/>",
								_params._info_db.materialkey_prop(itr_sale_data.MaterialID, "Name"),
								_params._info_db.materialkey_prop(itr_sale_data.MaterialID, "MaterialType") == MaterialType.Blueprint,
								_params._info_db.materialkey_prop(itr_sale_data.MaterialID, "Tier")
							))
						}
						else
						{
							itr_element.find(".material_info").html("")
						}
					}

					itr_element.find(".equipmentname").keypress(function(e){ if(e.which == 13) $(this).blur(); }).autocomplete({
						source: _params._info_db.get_available_equipmentnames(),
						change: function() {
							var tar_name = itr_element.find(".equipmentname").val();
							itr_sale_data.EquipmentID = _params._info_db.equipname_to_equipmentid(tar_name)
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
					itr_element.find(".material_id").change(function(){
						itr_sale_data.MaterialID = parseInt(itr_element.find(".material_id").val())
						var test_equipment_id = blueprint_material_id_to_equipment_id(itr_sale_data.MaterialID)
						if (_params._info_db.contains_equipment(test_equipment_id)) {
							itr_sale_data.EquipmentID = test_equipment_id
						}
						render_info()
					})

					render_info();
				}) // _day_items.forEach
			} // render__day_items = function() {
			_render_day_items_fn();

		});
	}

	rtv.save = function() {
		SPRequest.post_json(
			"/shop/create_gear_sales",
			{
				pw: _params.pw(),
				json: JSON.stringify([{
					SaleDay: _params._selected_day,
					AvailableItems: _day_items
				}])
			},
			function(success, response_text) {
				if (success == true) {
					_params.out("/shop/create_gear_sales SUCCESS:"+response_text)
				} else {
					_params.out("/shop/create_gear_sales ERROR:"+response_text);
				}
			}
		);
	}

	rtv.random_generate = function() {
		var tiers = {
			t1: [], t2: []
		}
		_params._info_db.all_equipment().filter(function(equip_data){
			return equip_data.Tier > 0 && equip_data.Craftable == false
		}).forEach(function(equip_data){
			if (equip_data.Tier == 1) {
				tiers.t1.push(equip_data)
			} else if (equip_data.Tier == 2) {
				tiers.t2.push(equip_data)
			}
		})

		var day_items = []
		var add_to_day_items = function(i, tar_item, pricetype, price, material_id) {
			day_items.push({
				SaleId: (i+1),
				EquipmentID: tar_item.EquipmentID,
				PriceType: pricetype,
				PriceValue: price,
				MaterialID: material_id
			})
		}

		var i = 0;
		for (; i < 2; i++) {
			var tar_list = tiers.t1
			var tar_index = Math.floor(Math.random()*tar_list.length)
			var tar_item = tar_list[tar_index]
			tar_list.splice(tar_index, 1)

			add_to_day_items(i, tar_item, CurrencyType.Coins, 200, -1)
		}
		for (; i < 4; i++) {
			var tar_list = tiers.t2
			var tar_index = Math.floor(Math.random()*tar_list.length)
			var tar_item = tar_list[tar_index]
			tar_list.splice(tar_index, 1)
			if (i == 2) {
				add_to_day_items(i, tar_item, CurrencyType.Coins, 750, -1)
			} else if (i == 3) {
				add_to_day_items(i, tar_item, CurrencyType.Coins, 750, -1)
			}
		}
		
		var available_blueprint_materialids = _params._info_db.get_all_materialids().filter(function(material_id){
			return _params._info_db.materialkey_prop(material_id,"MaterialType") == MaterialType.Blueprint && _params._info_db.materialkey_prop(material_id,"Tier") == 3
		})
		var tar_blueprint_materialid = array_random(available_blueprint_materialids)
		var test_equipment_id = blueprint_material_id_to_equipment_id(tar_blueprint_materialid)
		if (_params._info_db.contains_equipment(test_equipment_id)) {
			add_to_day_items(i, _params._info_db.get_equipment_info_for_key(test_equipment_id), CurrencyType.Coins, 1250, tar_blueprint_materialid)
			i++;
		}
		
		_replace_day_items_fn(day_items)
	}

	return rtv
}
