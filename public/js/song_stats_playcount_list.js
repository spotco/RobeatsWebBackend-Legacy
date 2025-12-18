function SongStatsPlaycountList(_params) {
  var self = {}
  
  var _list_root = $("#playcount_list")
  var _list_header = $("#playcount_list_header")
  var _list_proto = $("#playcount_list .playcount_list_proto")
  _list_proto.detach()

  self.update = function() {
    SPRequest.get_json("/songstats/get_playcount_list", function(success, str, data){
      render_data(data)
      _params._distribution_graph.render_playcount_data(data)
    }, _params.get_filter_params())
  }
  
  function render_data(data) {
    _list_header.detach()
    _list_root.empty()
    _list_root.append(_list_header)
    
    for (var i = 0; i < data.length; i++) {
        var itr = data[i]
        var itr_songid = itr.songid
        var itr_count = itr.count
        var itr_songname = _params._info_db.songkey_prop(itr_songid, "Name")
        var itr_difficulty = _params._info_db.songkey_prop(itr_songid, "Difficulty")
        var itr_onsale = itr.onsale
        
        var itr_element = _list_proto.clone()
        itr_element.find(".songtitle").text(itr_songname)
        itr_element.find(".playcount").text(itr_count)
        itr_element.find(".difficulty").text(itr_difficulty)
        itr_element.find(".onsale").text(itr_onsale)
        
        _list_root.append(itr_element)
    }
  }
  
  return self
}