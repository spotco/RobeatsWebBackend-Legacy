require_dependency 'web_err'

class ErrorreportController < ApplicationController

	@@client_errors = {}
	@@server_errors = {}
	
	def pw_check()
		verify_password(params[:pw])
	end
	
	def error_client
		verify_api_password()
		if params[:hash].nil? || params[:error].nil? || params[:stack].nil?
			render :status => 400, :plain => "ERR: needs hash, error, stack"
			return
		end
		@@client_errors[hash] = {
			:error => params[:error],
			:stack => params[:stack]
		}
		render :plain => "ok"
	end

	def error_server
		verify_api_password()
		if params[:hash].nil? || params[:error].nil? || params[:stack].nil?
			render :status => 400, :plain => "ERR: needs hash, error, stack"
			return
		end
		@@server_errors[hash] = {
			:error => params[:error],
			:stack => params[:stack]
		}
		render :plain => "ok"
	end

	def clear
		pw_check()
		@@client_errors = {}
		@@server_errors = {}
		render :plain => "ok"
	end

	def get_client_errors
		pw_check()
		render :json => @@client_errors
	end

	def get_server_errors
		pw_check()
		render :json => @@server_errors
	end
	
	def get_web_errors
		pw_check()
		render :json => WebErr.get_errs()
	end
	
	def clear_web_errors
		pw_check()
		WebErr.clear_errs()
		render :plain => "ok"
	end

	def show
		render :template => "errors"
	end
	
	@@server_web_error_queue = []
	
	def error_server_web
		verify_api_password()
		
		errors = JSON.parse(params[:errors])
		
		current_time = Time.now.to_i
		if (@@server_web_error_queue.length == 0) or ((current_time - @@server_web_error_queue.last[:time]) > 300)
			@@server_web_error_queue.push({
				:time => current_time
			})
		
			if @@server_web_error_queue.length > 100
				@@server_web_error_queue.shift()
			end
		end
		
		cur_element = @@server_web_error_queue.last
		
		errors.each { |url, count|
			if !url.is_a?(String) then throw "err1" end
			if !count.is_a?(Numeric) then throw "err2" end
				
			if cur_element[url].nil?
				cur_element[url] = 0
			end
			
			cur_element[url] = cur_element[url] + count
		}
		
		render :plain => "ok"
	end
	
	def get_serverweb_errors
		render :json => {
			:current_time => Time.now.to_i,
			:errors => @@server_web_error_queue
		}
	end

end
