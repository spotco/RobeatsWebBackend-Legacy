function NewsDisplay(_params) {
  var self = {}

  // match '/news/get', :via => [:get,:post], :to => 'news#get'
  // match '/news/write', :via => [:post], :to => 'news#write'

  var _newsdisplay = null;

  self.initialize = function() {
    _newsdisplay = $("#news_section .newsjson");
    $("#news_section .save").click(function(){
      _params.clearout();
      self.save();
    })
  }

  self.refresh_ui = function() {
    SPRequest.get_json("/news/get?dayid="+_params._selected_day,function(success, str, news_data) {
      $("#news_section .dayfrom").text(String(news_data.Day))
      var news_list = news_data.News

      _newsdisplay.val(JSON.stringify(news_list, null, 2))
    })
  }

  self.save = function() {
    SPRequest.post_json(
      "/news/write",
      {
        dayid: _params._selected_day,
        pw: _params.pw(),
        json: _newsdisplay.val()
      },
      function(success, response_text) {
        if (success == true) {
          _params.out("/news/write SUCCESS:"+response_text)
        } else {
          _params.out("/news/write ERROR:"+response_text);
        }
      }
    );
  }

  return self
}
