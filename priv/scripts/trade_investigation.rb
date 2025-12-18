tar_player = Player.where(:rbxname => "RamherdFIamer").first;
tar_player.player_owned_materials.each { |itr|
 if itr.count > 0 then
  puts "Material(%d) Count(%d)" % [itr.material_database.material_id, itr.count]
 end
};
nil

ReportEvent.where(:evtid => 3001).where(:param1 => 92384203).each { |itr|
 puts "P1(%d) P2(%d) Trade(%s)" % [itr.param1,itr.param2,itr.errstr]
};
nil

ReportEvent.where(:evtid => 3001).where(:param2 => 92384203).each { |itr|
 puts "P1(%d) P2(%d) Trade(%s)" % [itr.param1,itr.param2,itr.errstr]
};
nil

ReportEvent.where(:evtid => 3001).last(250).each { |itr|
 puts "P1(%s) P2(%s) Trade(%s)" % [
  Player.where(:rbxid => itr.param1).first.rbxname,
  Player.where(:rbxid => itr.param2).first.rbxname,
  itr.errstr
 ]
}

i = 3
start_time = (Time.now.utc - i.day).beginning_of_day
end_time = (Time.now.utc - i.day).end_of_day
ReportEvent.where(:evtid => 3001).where("created_at BETWEEN ? AND ?",start_time,end_time).count

ReportEvent.where(:evtid => 3001).count
<ReportEvent id: 2040162, evtid: 3001, param1: 103972519, param2: 174664090, errstr: "0 coins,---197 coins,">