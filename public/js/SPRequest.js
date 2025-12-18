if (!String.format) {
  String.format = function(format) {
    var args = Array.prototype.slice.call(arguments, 1);
    return format.replace(/{(\d+)}/g, function(match, number) { 
      return typeof args[number] != 'undefined'
        ? args[number] 
        : match
      ;
    });
  };
}

SPRequest = {}
SPRequest.get_json = function(url, callback, params) {
  if (params == null) { params = {} }
  $.ajax({
    type: "GET",
    url: url,
    data: params,
    complete: function(data) {
      var responseTextJson = {}
			try {
				responseTextJson = JSON.parse(data.responseText)
			} catch(e){}
			if (data.status == 200) {
				callback(true, data.responseText, responseTextJson)
			} else {
				callback(false, data.responseText, responseTextJson)
			}
    }
  })
}
SPRequest.get_json_with_params = function(url, params, callback) {
	SPRequest.get_json(url, callback, params)
}

SPRequest.post_json = function(url,obj,callback) {
	$.ajax({
		type: "POST",
		url: url,
		data: JSON.stringify(obj),
		dataType: 'json',
		contentType: 'application/json',
		complete: function(data) {
			var responseTextJson = {}
			try {
				responseTextJson = JSON.parse(data.responseText)
			} catch(e){}
			if (data.status == 200) {
				callback(true, data.responseText, responseTextJson)
			} else {
				callback(false, data.responseText, responseTextJson)
			}
		}
	});
}
