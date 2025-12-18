function SongStatsDistributionGraph(_params) {
  var self = {}
  
  var _ctx = document.getElementById("play_distribution_graph").getContext("2d")
  var _chart = null
  
  self.render_playcount_data = function(playcount_data) {
		if (_chart != null) {
		  _chart.destroy()
		}
		
		var max_difficulty = 0
		for (var i = 0; i < playcount_data.length; i++) {
			var itr = playcount_data[i]
			var itr_songid = itr.songid
			var itr_difficulty = _params._info_db.songkey_prop(itr_songid, "Difficulty")
			max_difficulty = Math.max(max_difficulty, itr_difficulty)
		}
		
		var difficulty_to_playcount = {}
		for (var i = 1; i <= max_difficulty; i++) {
			difficulty_to_playcount[i] = 0
		}
		
		for (var i = 0; i < playcount_data.length; i++) {
			var itr = playcount_data[i]
			var itr_songid = itr.songid
			var itr_count = itr.count
			var itr_difficulty = _params._info_db.songkey_prop(itr_songid, "Difficulty")
			difficulty_to_playcount[itr_difficulty] += itr_count
		}
		
    var labels = []
		var data = []
		for (var i = 1; i <= max_difficulty; i++) {
			labels.push(i)
			data.push(difficulty_to_playcount[i])
			
			console.log(i, difficulty_to_playcount[i])
		}
		
		_chart = new Chart(_ctx, { 
		  type: 'bar', 
		  data: { 
		    labels: labels, 
		    datasets: [{
					label: "Difficulty Distribution",
					data: data,
					borderColor: 'rgb(255, 99, 132)',
				 	fill: false
		    }] 
		  }
		})
  }
  
  return self
}