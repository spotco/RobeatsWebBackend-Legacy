require_dependency "mongoutil"

class WebErr
		
	@@message_to_err = {}
		
	def self.report_err(message, backtrace, params)
		mdb_error_log_write("WebErr", message, backtrace, params)
		
		key = message.gsub(/[1234567890]+/,"*")
		if !@@message_to_err.key?(key)
			
			if @@message_to_err.length > 1000
				@@message_to_err.delete(@@message_to_err.keys.first)
			end
			
			@@message_to_err[key] = {
				:message => message,
				:backtrace => backtrace,
				:count => 0,
				:params => params
			}
		end
		@@message_to_err[key][:count] += 1
	end
	
	def self.get_errs()
		rtv = []
		@@message_to_err.each { |key, obj|
			itr = obj.clone()
			itr[:key] = key
			rtv << itr
		}
		return rtv
	end
	
	def self.clear_errs()
		@@message_to_err.clear()
	end	
	
end