ActiveRecord::Base.logger.level = 1
tar_player = Player.where(:rbxname => "xxtycoonmasterxx2009").first;
ReportEvent.where(:evtid => 3001).where("(param1 = ?) OR (param2 = ?)", tar_player.rbxid, tar_player.rbxid).order(:created_at).each { |itr|
  p1 = Player.where(:rbxid => itr.param1).first
  p2 = Player.where(:rbxid => itr.param2).first
  print("P1(%s)[%s] P2(%s)[%s] Time(%s) Trade(%s)\n" % [p1.rbxname, p1.banned.to_s, p2.rbxname, p2.banned.to_s, itr.created_at, itr.errstr])
};
nil