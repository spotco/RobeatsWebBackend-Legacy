def mdb_report_event
	if $mongodb.nil? then return end
	return $mongodb[:report_evt]
end

def mdb_report_event_create_index
	if $mongodb.nil? then return end
	#mdb_report_event().indexes.drop_all
	mdb_report_event().indexes.create_many([
		{ key: { created_at: 1 }, expire_after: 4.weeks.to_i },
		{ key: { evtid: 1 }},
		{ key: { param1: 1 }},
		{ key: { param2: 1 }}
	])
end

def mdb_log_report_event(evtid, param1, param2, errstr)
	if $mongodb.nil? then return end
	begin
		mdb_report_event().insert_one({
		  created_at: Time.now,
			env: ENV["RAILS_ENV"],
		  evtid: evtid,
			param1: param1,
			param2: param2,
			errstr: errstr
		})
	rescue
	end
end

#--------------------

def mdb_match_end_evt_player
	if $mongodb.nil? then return end
	return $mongodb[:match_end_evt_player]
end

def mdb_match_end_evt_player_create_index
	if $mongodb.nil? then return end
	#mdb_match_end_evt_player().indexes.drop_all
	mdb_match_end_evt_player().indexes.create_many([
		{ key: { created_at: 1 }, expire_after: 4.weeks.to_i },
		{ key: { rbxid: 1 }},
		{ key: { songkey: 1 }}
	])
end

def mdb_log_match_end_evt_player(rbxid, songkey, score, naked_score, accuracy, avg_ms_delta, avg_ms_delta_ct, perfect_time)
	if $mongodb.nil? then return end
	begin
		mdb_match_end_evt_player().insert_one({
		  created_at: Time.now,
			env: ENV["RAILS_ENV"],
			rbxid: rbxid, 
			songkey: songkey,
			score: score, 
			naked_score: naked_score, 
			accuracy: accuracy, 
			avg_ms_delta: avg_ms_delta, 
			avg_ms_delta_ct: avg_ms_delta_ct, 
			perfect_time: perfect_time
		})
	rescue
	end
end

#--------------------

def mdb_playerblob_changelist
	if $mongodb.nil? then return end
	return $mongodb[:playerblob_changelist]
end

def mdb_playerblob_changelist_create_index
	if $mongodb.nil? then return end
	#mdb_playerblob_changelist().indexes.drop_all
	mdb_playerblob_changelist().indexes.create_many([
		{ key: { created_at: 1 }, expire_after: 3.days.to_i },
		{ key: { rbxid: 1 }}
	])
end

def mdb_log_playerblob_changelist(rbxid, changelist)
	if $mongodb.nil? then return end
	begin
		mdb_playerblob_changelist().insert_one({
		  created_at: Time.now,
			env: ENV["RAILS_ENV"],
			rbxid: rbxid,
			changelist: changelist
		})
	rescue
	end
end

#--------------------

def mdb_moderation_log
	if $mongodb.nil? then return end
	return $mongodb[:moderation_log]
end

def mdb_moderation_log_create_index
	if $mongodb.nil? then return end
	#mdb_moderation_log().indexes.drop_all
	mdb_moderation_log().indexes.create_many([
		{ key: { rbxid: 1 }},
		{ key: { created_at: 1 }}
	])
end

def mdb_moderation_log_write(ip, rbxname, rbxid, message)
	if $mongodb.nil? then return end
	begin
		mdb_moderation_log().insert_one({
		  created_at: Time.now,
			rbxname: rbxname,
			rbxid: rbxid,
			ip: ip,
			message: message
		})
	rescue
	end
end

#--------------------

def mdb_error_log
	if $mongodb.nil? then return end
	return $mongodb[:error_log]
end

def mdb_error_log_create_index
	if $mongodb.nil? then return end
	#mdb_error_log().indexes.drop_all
	mdb_error_log().indexes.create_many([
		{ key: { created_at: 1 }, expire_after: 5.days.to_i }
	])
end

def mdb_error_log_write(source, message, backtrace, params)
	if $mongodb.nil? then return end
	begin
		mdb_error_log().insert_one({
			created_at: Time.now,
			source: source,
			message: message.to_s,
			backtrace: backtrace.to_s,
			params: params.to_s
		})
	rescue
	end
end

#--------------------

def mdb_test
	if $mongodb.nil? then return end
	return $mongodb[:test]
end