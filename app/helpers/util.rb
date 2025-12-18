require_dependency 'redisutil'

# Modify this variable to time travel
# NOTE: Backwards time travel REQUIRES redis dev cache reset - cached playerblobs have invalid LastModifiedTime
$debug_time_offset = (0).weeks + (0).days + (0).seconds

$time_offset = (-8).hours # Midnight PST (-8:00 UTC)

$pss_enabled = true
$write_matchendevt_enabled = false
$write_reportevt_enabled = true
$write_playerblob_changelist_enabled = true
$mdb_log = true

def time()
	return Time.now.utc + $time_offset + $debug_time_offset
end

def get_day_id
  return ((time().beginning_of_day - ("2017-6-23".to_time(:utc) + $time_offset)) / 86400).to_i
end

def get_time_to_next_day
	return ((time() + 1.day).beginning_of_day - time()).to_i
end

$day_of_week_offset = -3

def get_week
	return get_week_for_dayid(get_day_id())
end

def get_week_for_dayid(dayid)
	return ((dayid + $day_of_week_offset) / 7).to_i
end

def get_day_of_week_for_dayid(dayid)
	return (dayid + $day_of_week_offset) % 7
end

def get_time_to_next_week
	return (6 - get_day_of_week_for_dayid(get_day_id())).days.to_i + get_time_to_next_day()
end

$month_offset = 10
$year_offset = 2019
def get_month(date=nil)
	if date.nil? then date = time() end
	return (date.month - $month_offset) + (date.year - $year_offset) * 12
end

def get_days_in_month(date=nil)
	if date.nil? then date = time() end
	return (date.end_of_month.to_date - date.beginning_of_month.to_date).to_i
end

def get_day_of_month(date=nil)
	if date.nil? then date = time() end
	return (date.to_date - date.beginning_of_month.to_date).to_i
end

def get_time_to_next_month(date=nil)
	if date.nil? then date = time() end
	return (date.end_of_month - date).to_i
end

def get_month_for_dayid(dayid)
	dayid_delta = dayid - get_day_id()
	date = time().beginning_of_day + dayid_delta.days
	return get_month(date)
end

def running_avg(avg, val, ct)
  avg -= (avg / ct)
  avg += (val / ct)
  return avg
end

$write_password2 = ""
def verify_password(password)
  pass_ok = false
  
  if Rails.env.development? || Rails.env.staging?
    if password == "====API_KEY===="
      pass_ok = true
    end
  end
  
#   if password == $write_password || password == $write_password2
  if password == $write_password2
    pass_ok = true
  end

  if !pass_ok
    throw "invalid password"
  end
end

$data_updated_time_key = "DATA_UPDATED_TIME"
def notify_data_updated()
	redis_set($data_updated_time_key, Time.now.to_i)
end

def get_data_updated_time()
	val = redis_get($data_updated_time_key)
	if val.nil?
		val = 0
	else
		val = val.to_i
	end
	return val
end

def reload
	reload!()
end

#--------- ruby improvements

module Boolean; end
class TrueClass; include Boolean; end
class FalseClass; include Boolean; end

module AttrAccessorWithDefault
	def attr_accessor_with_default(name, default)
		writer_name = (name.to_s + "=").to_sym
		if !self.respond_to?(writer_name)
			self.class_eval {
				attr_accessor name
			}
		end
		self.send(writer_name, default)
	end
	
	def send_write(sym, val)
		self.send((sym.to_s + "="), val)
	end
end

class Object
	def to_b
		ActiveModel::Type::Boolean.new.cast(self)
	end
end

#---------

def type_cmp(a,b)
	if a.is_a?(Boolean) && b.is_a?(Boolean)
		return true
	else
		return a.class == b.class
	end
end

#---------

def json_validate(json_str)
	json_obj = JSON.parse(json_str)
	json_obj.each { |k, v|
		if v.is_a?(Float) then
			json_obj[k] = v.round(2)
		end
	}
	return ActiveSupport::JSON.encode(json_obj)
end

def symbols_to_strs(obj)
	return JSON.parse(ActiveSupport::JSON.encode(obj))
end