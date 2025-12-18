ActiveRecord::Base.logger.level = 1;
tar_player_id = 1920689143;
require_dependency "mongoutil"; 
mdb_report_event().find({
  "evtid": 1007,
  "$or" => [ { "param1": tar_player_id }, { "param2": tar_player_id } ] 
}).each { |itr|
  p1 = Player.where(:rbxid => itr["param1"]).last
  p2 = Player.where(:rbxid => itr["param2"]).last
  print("P1(%s)<%s>[Banned: %s] P2(%s)<%s>[Banned: %s] Time(%s) Trade(%s)\n" % [p1.rbxname, p1.rbxid, p1.banned.to_s, p2.rbxname, p2.rbxid, p2.banned.to_s, itr["created_at"], itr["errstr"]])
}