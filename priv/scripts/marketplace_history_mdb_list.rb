#begin; load "priv/scripts/marketplace_history_mdb_list.rb"; rescue => e; puts "Error in script.rb: #{e.message}"; puts e.backtrace.join("\n"); end
ActiveRecord::Base.logger.level = 1;
#tar_player_id = 8694382645;
require_dependency "mongoutil"; 

ids_list = [
8843387544,8694382645,157521158,8852997405,8852998871,8853002388,8852994092,8853025018,8853042409,8853041064,8853036084,8853054032,1934798507,5350779210,8643553172,5187611301,8410237186,2872502810,8853489508,8853504995,8853534432,8853686565,8853773094,8853869696,8853795596,8853845517,8853863568
]
for tar_player_id in ids_list do
	mdb_report_event().find({
	"evtid": 1007,
	"$or" => [ { "param1": tar_player_id }, { "param2": tar_player_id } ] 
	}).each { |itr|
	p1 = Player.where(:rbxid => itr["param1"]).last
	p2 = Player.where(:rbxid => itr["param2"]).last
	print("P1(%s)<%s>[Banned: %s] P2(%s)<%s>[Banned: %s] Time(%s) Trade(%s)\n" % [p1.rbxname, p1.rbxid, p1.banned.to_s, p2.rbxname, p2.rbxid, p2.banned.to_s, itr["created_at"], itr["errstr"]])
	}
end