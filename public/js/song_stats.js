var _params = {
  _info_db: null,
  _playcount_list: null,
  _distribution_graph: null,
  
  _timeframe_days: 1,
  _day_offset: 0,
  _limit: 20,
  
  get_filter_params: function() { 
    return { 
      timeframe_days: _params._timeframe_days,
      day_offset: _params._day_offset,
      limit: _params._limit
    }
  }
}

function init_ui() {
  _params._playcount_list = SongStatsPlaycountList(_params)
  _params._distribution_graph = SongStatsDistributionGraph(_params)
  
  $("#timeframe").change(function(){ refresh_ui() })
	$("#day_offset").change(function() { refresh_ui() })
  $("#limit").change(function(){ refresh_ui() })
  $("#update").click(function(){ update() })
  refresh_ui()
  update()
}

function update() {
  _params._playcount_list.update()
}

function refresh_ui() {
  _params._timeframe_days = $("#timeframe").val()
	_params._day_offset = $("#day_offset").val()
  _params._limit = $("#limit").val()
}

$(function() {
  _params._info_db = InfoDb();
  _params._info_db.initialize(function(){
    init_ui();
  })
})