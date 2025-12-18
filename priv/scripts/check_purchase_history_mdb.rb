require_dependency "mongoutil"; mdb_report_event().find({
  "evtid"=>1001, #ReportEvt_RobuxShopSale
  #"param1"=>1 #receipt_productid
  "param2"=>555981311 #receipt_userid
}).sort(["created_at","asc"]).each { |itr|
  puts "time(%s) evtid(%s) param1(%s) param2(%s) errstr(%s)" % [itr["created_at"], itr["evtid"], itr["param1"], itr["param2"], itr["errstr"]]
}