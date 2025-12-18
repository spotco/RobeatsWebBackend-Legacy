require_dependency "mongoutil"; mdb_report_event().find({
  "$or"=>[{"param1"=>844430779},{"param2"=>844430779},{"param1"=>844432224},{"param2"=>844432224}]
  #"param1": 844430779 #ReportEvt_ESReportExploitDetected
}).sort(["created_at","asc"]).each { |itr|
  puts "time(%s) evtid(%s) param1(%s) param2(%s) errstr(%s)" % [itr["created_at"], itr["evtid"], itr["param1"], itr["param2"], itr["errstr"]]
}