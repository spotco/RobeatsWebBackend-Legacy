require_dependency "mongoutil"; 
query = mdb_report_event().find({
    "evtid":3017,
    "created_at": {'$gt' => Time.now - 10000.hours}
}).sort(["created_at","asc"]);
query.each { |itr|
    puts "time(%s) evtid(%s) param1(%s) param2(%s) errstr(%s)" % [itr["created_at"], itr["evtid"], itr["param1"], itr["param2"], itr["errstr"]]
};
puts "(%d) failures in the last 24 hours" % [query.count]