function DayEventList(_params) {
	var rtv = {}
	
	var _section_list
	var _proto
	var _day_items = []
	var _add_element_fn
	var _render_day_items_fn
	
	rtv.get_day_items = function() {
		return _day_items
	}
	
	var DAY_EVENT_TYPE_TO_NAME = {}
	Object.keys(DayEventType).forEach(function(day_event_type_name) {
		DAY_EVENT_TYPE_TO_NAME[DayEventType[day_event_type_name]] = day_event_type_name
	})
	
	rtv.initialize = function() {
		_section_list = $("#day_events_section .display_list")
		_proto = $("#day_events_section .display_list_element")
		_proto.detach()
		
		var add_event_type_section = $("#day_events_section .addeventtype")
		add_event_type_section.empty()
		Object.keys(DayEventType).forEach(function(day_event_type_name) {
			add_event_type_section.append($("<option>").val(DayEventType[day_event_type_name]).text(day_event_type_name))
		})
		
		$("#day_events_section .save").click(function(){
			_params.clearout()
			rtv.save()
		})
		
		$("#day_events_section .add").click(function(){
			_add_element_fn()
		})
	}
	
	rtv.refresh_ui = function() {
		_section_list.empty()
		_add_element_fn = null
		_day_items = null
		
		SPRequest.get_json("/liveops/get_day_event?dayid="+_params._selected_day, function(success, str, event_data) {
			$("#day_events_section .dayfrom").text(event_data.Day)
			_day_items = event_data.Events
			
			_add_element_fn = function() {
				var eventid = 1
				while (_day_items.reduce(function(cur,val){ return cur && (val.EventId != eventid) }, true) != true) {
					eventid++
				}
				
				var neu_element = {
					EventId: eventid,
					Param1: $("#day_events_section .addeventtype").val(),
					Param2: 0,
					Param3: 0,
					Msg: ""
				}
				
				if (_params.options.GuardArtistDayEvent == true) {
					SPRequest.get_json("/liveops/get_day_event?dayid="+(_params._selected_day-1), function(success, str, prev_day_event_data) {
						if (neu_element.Param1 == DayEventType.ArtistEvent) {
							var prev_day_artistevent_info = day_items_get_artistevent_info(prev_day_event_data.Events)
							if (prev_day_artistevent_info.has_artistevt && prev_day_artistevent_info.artistevt_day > 0) {
								neu_element.Param2 = prev_day_artistevent_info.artistevt_id
								neu_element.Param3 = prev_day_artistevent_info.artistevt_day - 1
							} else {
								neu_element.Param3 = 6
							}
						}
						
						_day_items.push(neu_element)
						_render_day_items_fn()
					})
				} else {
					_day_items.push(neu_element)
					_render_day_items_fn()
				}
			}
			
			_render_day_items_fn = function() {
				_section_list.empty()
				_day_items.forEach(function(itr_day_item, i_day_item) {
					//{ EventId: eventid, Param1: 0, Param2: 0, Param3: 0, Msg: "" }
					var itr_element = _proto.clone()
					_section_list.append(itr_element)
					
					var render_info = function() {
						itr_element.find(".eventid").text(itr_day_item.EventId)
						itr_element.find(".param1").val(itr_day_item.Param1)
						itr_element.find(".eventtype").text(
							String.format("({0})", DAY_EVENT_TYPE_TO_NAME[itr_day_item.Param1])
						)
						if (itr_day_item.Param1 == DayEventType.ArtistEvent) {
							itr_element.find(".eventtype").append(" " + _params._info_db.artisteventkey_get_name(itr_day_item.Param2))
						}
						itr_element.find(".param2").val(itr_day_item.Param2)
						itr_element.find(".param3").val(itr_day_item.Param3)
						itr_element.find(".msg").val(itr_day_item.Msg)
					}
					render_info()
					
					itr_element.find(".param1").change(function(){
						itr_day_item.Param1 = parseInt(itr_element.find(".param1").val())
						render_info()
					})
					itr_element.find(".param2").change(function(){
						itr_day_item.Param2 = parseInt(itr_element.find(".param2").val())
						render_info()
					})
					itr_element.find(".param3").change(function(){
						itr_day_item.Param3 = parseInt(itr_element.find(".param3").val())
						render_info()
					})
					itr_element.find(".msg").change(function(){
						itr_day_item.Msg = parseInt(itr_element.find(".msg").val())
						render_info()
					})
					
					itr_element.find(".remove").click(function(){
						_day_items.splice(i_day_item, 1)
						_render_day_items_fn()
					})
					
				})
			} // _render_day_items_fn
			_render_day_items_fn()
			
		})
	}
	
	rtv.save = function() {
		var send_save_request = function() {
			SPRequest.post_json(
				"/liveops/create_day_event",
				{
					pw: _params.pw(),
					dayid: _params._selected_day,
					json: JSON.stringify(_day_items)
				},
				function(success, response_text) {
					if (success == true) {
						_params.out("/liveops/create_day_event SUCCESS:"+response_text)
					} else {
						_params.out("/liveops/create_day_event ERROR:"+response_text)
					}
				}
			)
		}
		
		if (_params.options.GuardArtistDayEvent == true) {
			SPRequest.get_json("/liveops/get_day_event?dayid="+(_params._selected_day-1), function(success, str, prev_day_event_data) {				
				var prev_day_artistevent_info = day_items_get_artistevent_info(prev_day_event_data.Events)
				if (prev_day_artistevent_info.has_artistevt) {
					var cur_day_artistevent_info = day_items_get_artistevent_info(_day_items)
					
					if (prev_day_artistevent_info.has_artistevt && prev_day_artistevent_info.artistevt_day > 0) {
						if (prev_day_artistevent_info.artistevt_id != cur_day_artistevent_info.artistevt_id) {
							return _params.out("[ERROR] prev day artisteventid != cur day artisteventid")
						}
						if ((prev_day_artistevent_info.artistevt_day-1) != cur_day_artistevent_info.artistevt_day) {
							return _params.out("[ERROR] prev day artisteventid day+1 != cur day artisteventid day")
						}
						send_save_request()
					} else {
						send_save_request()
					}
					
				} else {
					send_save_request()
				}
			})
			
		} else {
			send_save_request()
		}
	}
	
	return rtv
}