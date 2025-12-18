if Rails.env.development? || Rails.env.staging? || Rails.env.redisenv? then
else
	$mongodb = Mongo::Client.new(
		[ '172.30.3.213:27017' ],
		:server_selection_timeout => 0.1, 
		:connect_timeout => 0.5, 
		:socket_timeout => 0.5,
		:write => { :w => 0 }
	)
	Mongo::Logger.logger.level = Logger::INFO
end

# require_dependency "mongoutil"; mdb_report_event_create_index(); mdb_match_end_evt_player_create_index(); mdb_playerblob_changelist_create_index()

# require_dependency "mongoutil"; mdb_log_report_event(0,0,0,"test"); puts "finished"
#mongodb = Mongo::Client.new([ '35.165.123.252:27017' ], :server_selection_timeout => 0.1, :connect_timeout => 1.5, :socket_timeout => 1.5, :write => { :w => 0 }); mongodb[:test].insert_one({test: {test1: 0, test2: 1}})