ActiveRecord::Base.logger.level = 1;
require_dependency "mongoutil"; 
mdb_report_event().find({
  "evtid": 3024
}).each { |itr|
  p1 = Player.where(:rbxid => itr["param1"]).last
  errstr = itr["errstr"]
  created_at = itr["created_at"]
  print("SusPlayer(#{p1.rbxname})<#{p1.rbxid}> Time(#{created_at}) Msg(#{errstr})\n")
}