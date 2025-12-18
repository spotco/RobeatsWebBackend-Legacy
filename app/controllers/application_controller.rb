require_dependency 'util'
require_dependency 'web_err'

class ApplicationController < ActionController::Base

	@@action_metrics_days = {}
	@@db_size = {}
	@@db_table_sizes = {}
	#around_action :collect_action_metrics

	def get_db_size
		size = 0
		query_result = ActiveRecord::Base.connection.execute("SELECT pg_database.datname, pg_database_size(pg_database.datname) AS size FROM pg_database;")
		query_result.each {|x|
			if x["datname"] == "robeats_db_prod"
				size = x["size"]
			end
		}
		return size
	end
	
	def verify_api_password
		verify_password(params[:__apikey])
	end

	def get_database_tables_sizes
		rtv = {}
		begin
			Dir[Rails.root.join('app/models/*.rb').to_s].each do |filename|
				begin
					target_model = File.basename(filename, '.rb').camelize.constantize
					next unless target_model.ancestors.include?(ActiveRecord::Base)
					rtv[target_model.name] = target_model.db_size()
				rescue
				end
			end
		rescue
		end
		return rtv
	end

	def collect_action_metrics
		start = Time.now
		
		begin
			yield
		rescue Exception => e
			warn("-------- SPERROR")
			warn(e.message)
			warn(e.backtrace)
			warn(params.inspect)
			warn("-------- END SPERROR ")
			WebErr.report_err(e.message, e.backtrace, params.inspect)
			throw e
		end
			
		begin
			if controller_name == "stats"
				return
			end
			duration = Time.now - start
			fn_name = "%{str1}#%{str2}" % { :str1 => controller_name, :str2 => action_name }

			current_day = get_day_id()
			if @@action_metrics_days[current_day].nil?
				if @@action_metrics_days.count > 100
					@@action_metrics_days = {}
					@@db_size = {}
					@@db_table_sizes
				end

				@@action_metrics_days[current_day] = {}
				@@db_size[current_day] = get_db_size()
				@@db_table_sizes[current_day] = get_database_tables_sizes()
			end

			action_metrics_day = @@action_metrics_days[current_day]

			if action_metrics_day[fn_name].nil?
				action_metrics_day[fn_name] = { :avg_duration => 0, :count => 0 }
			end

			metric = action_metrics_day[fn_name]
			metric[:avg_duration] = running_avg(metric[:avg_duration], duration, metric[:count] + 1)
			metric[:count] += 1
		rescue
		end
	end
	
	def validate_spid(spid)
		@tar_instance = ServerInstance.find_by(spid: spid)
		if @tar_instance == nil
			throw "Server instance SPID not found"
		end
		return @tar_instance
	end
	
	def validate_param_spid(params)
		return validate_spid(params[:spid])
	end

	def get_day
		#called by game server
		render :json => { 
			:Day => get_day_id(), 
			:Time => Time.now,
			:SecondsToNextDay => get_time_to_next_day(),
			:Week => get_week(),
			:DataUpdatedTime => get_data_updated_time(),
			:GlobalTime => Time.now.to_i,
			:SecondsToNextWeek => get_time_to_next_week(),
			:Month => get_month(),
			:SecondsToNextMonth => get_time_to_next_month(),
		}
	end

	def get_day_info
		#used by liveops_view
		tar_day_id = get_day_id()
		if !params[:dayid].nil?
			tar_day_id = params[:dayid].to_i
		end
		dayid_delta = tar_day_id - get_day_id()
		date = time().beginning_of_day + dayid_delta.days
		render :json => {
			:Day => date.day,
			:Month => date.month,
			:Year => date.year,
			:DayID => tar_day_id,
			:WeekID => get_week_for_dayid(tar_day_id),
			:DayOfWeek => get_day_of_week_for_dayid(tar_day_id),
			:MonthID => get_month(date),
			:DayOfMonth => get_day_of_month(date),
			:DaysInMonth => get_days_in_month(date),
			:DataUpdatedTime => get_data_updated_time(),
			
			:SecondsToNextDay => get_time_to_next_day(),
		}

	end

	def status
		render :plain => "online"
	end

	def home
		render :plain => ""
	end
	
	def perftest
		render :template => "perftest"
	end

	
	def test
		render :json => {:val => Float::INFINITY}
	end
	# def get_web_errors
	#   render :plain => `cat log/production.log`
	# end
	# 
	# def clear_web_errors
	#   `echo > log/production.log`
	#   render :plain => "ok"
	# end

end
