function GenerateRankLua(_params) {
	var self = {}
	
	function calculate_percentile_limit(z_val, mean, stdev) {
		return Math.floor(mean + z_val * stdev)
	}
	
	function reconcile_calc_rank_vals(pctl_score, calc_score, pctl_weight, calc_weight, print_msg, stats_out) {
		if (print_msg && stats_out) {
			stats_out.str += String.format('{0}:{1},',print_msg,pctl_score - calc_score)
		}
		return pctl_score * pctl_weight + calc_score * calc_weight
	}
	
	function make_scatterplot(idname, plotdatas) {
		
		var datasets = []
		for (var i = 0; i < plotdatas.length; i++) {
			var itr_data = plotdatas[i]
			datasets.push({
				label: "data_" + i,
				borderColor: COLORS.index(i),
				data: itr_data
			})
		}
		
		
		new Chart(document.getElementById(idname).getContext("2d"), { 
			type: 'scatter',
			data: {
				datasets: datasets
			},
			options: {
					title: {
							display: true,
							text: idname
					},
					tooltips: {
					 mode: 'nearest',
					 callbacks: {
						label: function(tooltipItem, data) {
							var obj = data.datasets[0].data[tooltipItem.index]
							return String.format("{0} - ({1},{2})",obj.name,obj.x,obj.y)
						}
					 }
				}
			}
		})
	}
	
	function all_request_completed(stat_data) {
		
		var difficulty_aplus_variation = []
		var difficulty_a_variation = []
		var difficulty_b_variation = []
		var difficulty_c_variation = []
		
		var playcount_aplus_variation = []
		var playcount_a_variation = []
		var playcount_b_variation = []
		var playcount_c_variation = []

		var stats_str_out = "["
		var str_out = "local SongStatData = {}\n"
		for (var i = 0; i < stat_data.length; i++) {
			var itr = stat_data[i]
			
			var mean = itr.geared_mean
			var stdev = itr.geared_stdev
			var naked_max = itr.naked_max
			
			var name = _params._info_db.songkey_prop(itr.songid, "Name")
			var difficulty = _params._info_db.songkey_prop(itr.songid, "Difficulty")
			var playcount = itr.playcount
			
			if (isNaN(mean) || playcount < 200 || difficulty <= 0) { continue; }
			
			var pctl_30 = calculate_percentile_limit(-1.03, mean, stdev)
			var pctl_50 = calculate_percentile_limit(0, mean, stdev)
			var pctl_75 = calculate_percentile_limit(1.03, mean, stdev)
			var pctl_90 = calculate_percentile_limit(1.64, mean, stdev)
			var pctl_97 = calculate_percentile_limit(2.24, mean, stdev)
			var pctl_99 = calculate_percentile_limit(2.57, mean, stdev)
			
			var calc_c = naked_max * 0.25
			var calc_b = naked_max * 0.5
			var calc_a = naked_max * 0.75
			var calc_aplus = naked_max * 0.9
			var calc_s = naked_max * 1.05
			var calc_splus = naked_max * 1.175
			
			var stats_out = { str: "{" }
			stats_out.str += String.format('Name:"{0}", Difficulty:{1}, ', name, difficulty)
			
			var c_rank = reconcile_calc_rank_vals(pctl_30, calc_c, 0, 1, "C", stats_out)
			var b_rank = reconcile_calc_rank_vals(pctl_50, calc_b, 0, 1, "B", stats_out)
			var a_rank = reconcile_calc_rank_vals(pctl_75, calc_a, 0, 1, "A", stats_out)
			var aplus_rank = reconcile_calc_rank_vals(pctl_90, calc_aplus, 0, 1, "AP", stats_out)
			var s_rank = reconcile_calc_rank_vals(pctl_97, calc_s, 0, 1)
			var splus_rank = reconcile_calc_rank_vals(pctl_99, calc_splus, 0, 1)
			
			stats_out.str += String.format(',PlayCount:"{0}"', playcount)
			stats_out.str += "},\n"
			
			var variation_aplus = ((pctl_90 - calc_aplus) / (naked_max))
			var variation_a = ((pctl_75 - calc_a) / (naked_max))
			var variation_b = ((pctl_50 - calc_b) / (naked_max))
			var variation_c = ((pctl_30 - calc_c) / (naked_max))
			//var variation = ((pctl_90 - calc_aplus) + (pctl_75 - calc_a) + (pctl_50 - calc_b) + (pctl_30 - calc_c)) / naked_max
			difficulty_aplus_variation.push({ x: difficulty, y: variation_aplus, name: name })
			difficulty_a_variation.push({ x: difficulty, y: variation_a, name: name })
			difficulty_b_variation.push({ x: difficulty, y: variation_b, name: name })
			difficulty_c_variation.push({ x: difficulty, y: variation_c, name: name })
			
			playcount_aplus_variation.push({ x: playcount, y: variation_aplus, name: name })
			playcount_a_variation.push({ x: playcount, y: variation_a, name: name })
			playcount_b_variation.push({ x: playcount, y: variation_b, name: name })
			playcount_c_variation.push({ x: playcount, y: variation_c, name: name })
			
			str_out += String.format("SongStatData[{0}] = { C = {1}; B = {2}; A = {3}; APlus = {4}; S = {5}; SPlus = {6}; } --{7}\n",
				itr.songid, 
				c_rank, 
				b_rank, 
				a_rank, 
				aplus_rank, 
				s_rank, 
				splus_rank,
				name
			)
			
			stats_str_out += stats_out.str
		}
		str_out += "return SongStatData"
		$("#generate_rank_lua_out").text(str_out)
		
		stats_str_out += "]"
		$("#generate_rank_stats_out").text(stats_str_out)
		
		//make_scatterplot("playcount_to_variation", playcount_to_variation_avg)
		make_scatterplot("difficulty_to_variation", [
			difficulty_aplus_variation,
			difficulty_a_variation,
			difficulty_b_variation,
			difficulty_c_variation
		])
		make_scatterplot("playcount_to_variation", [
			playcount_aplus_variation,
			playcount_a_variation,
			playcount_b_variation,
			playcount_c_variation
		])
	}
	
	$("#generate_rank_lua").click(function(){
		var queue = []
		_params._info_db.all_songs().forEach(function(itr){
			queue.push(itr.SongID)
		})
		var request_total = queue.length
		
		var stat_data = []
		var request = null
		var intervalID
		intervalID = setInterval(function() {
			if (request != null) { return; }
			if (queue.length == 0) {
				clearInterval(intervalID)
				all_request_completed(stat_data)
				return;
			}
			
			request = queue.shift()
			SPRequest.get_json("/scorestats/get_song_stats", function(success, str, data){
				$("#generate_rank_lua_out").text("Loaded "+request+" of "+request_total)
				stat_data.push(data)
				request = null
			}, { songid: request })
			
		}, 20)
	})
	
	return self
}