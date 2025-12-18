Mongo::Logger.logger.level = Logger::FATAL;
whitelist_names = Set[
  "Gearbeats", 
  "osumaniaaa",
  "Ascend_ant",
  "Its_Rxi",
  "WinterBreads",
  "FaZerepellent2",
  "scepuwu",
  "txcisty",
  "thursdaynite",
  "Expandion",
  "4t3x_textr1rB",
  "bonnie2k2",
  "kzhan345",
  "Emiratess123",
  "ASharpp",
  "supermok",
  "strong11123",
  "Opalotic",
  "VliXeS",
  "k0n673b",
  "robetasgodmanz",
  "degalaxyge",
  "xXVale2_Danz4Xx",
  "Famiicxn",
  "BloodDetector",
  "Nullight",
  "773zen",
  "gamernarf",
  "EduKofMCPE",
  "CursedPlague",
  "xdavidtmr",
  "Signicial",
  "Victoroose",
  "ItsGameGamingz",
  "jp10455",
  "kakashi_sensai12",
  "Vysprophobia",
  "Grexyen",
  "Sho0tMePlease",
  "sinv9",
  "83LTA",
  "61xp",
  "page",
  "Ricizuss",
  "Sonostor",
  "ImBadAtFF",
  "ARobloxPianist",
  "Nepijin",
  "nocturn1979",
  "Fasku",
  "harht",
  "Purotic",
	"KillerPhoenix666"
];

songkey_to_difficulty = {};
skip_rbxids = Set[];
rbxid_to_player = {};
songkey_to_songdatabase = {};
to_process = [];
to_delete = [];
require_dependency "mongoutil"; mdb_match_end_evt_player().find({
  "avg_ms_delta": {'$lt' => 8.0},
  "avg_ms_delta_ct": {'$gt' => 50},
  "accuracy": {'$gt' => 0.99}
}).each { |itr|
  itr_rbxid = itr["rbxid"];
  itr_songkey = itr["songkey"];
  if !songkey_to_difficulty.include?(itr_songkey)
    itr_song_database = SongDatabase.where(:id => SongDatabase.songdatabase_id_for_songkey(itr_songkey)).first;
    songkey_to_songdatabase[itr_songkey] = itr_song_database;
    songkey_to_difficulty[itr_songkey] = itr_song_database.difficulty;
  end
  itr_difficulty = songkey_to_difficulty[itr_songkey];
  if itr_difficulty < 16 then
    next;
  end
  to_delete << itr;
  if skip_rbxids.include?(itr_rbxid) then
    next;
  end;
  itr_player = Player.where(:rbxid => itr_rbxid).first;
  if itr_player.nil? or itr_player.banned == true or whitelist_names.include?(itr_player.rbxname) then
    skip_rbxids.add(itr_rbxid);
    next;
  end
  rbxid_to_player[itr_rbxid] = itr_player;
  to_process << itr;
  skip_rbxids.add(itr_rbxid);
};
def ban_player_id(tar_rbxid, notes)
  Player.where(:rbxid => tar_rbxid).each { |tar_player|
    tar_player.banned = true;
    tar_player.warning = "Your account has been locked because of a suspicious play.";
    tar_player.notes = notes;
    tar_player.last_modified = Time.now.to_i;
    tar_player.save();
    redis_del(Playerblob.__redis_playerblob_key_for_rbxid_dayid(tar_player.rbxid,get_day_id()));
    PlayerSongStat.where(:player_id => tar_player.id).each { |itr_playersongstat|
      pssredis_remove_playersongstat(itr_playersongstat.id);
    };
    PlayerSongStat.where(:player_id => tar_player.id).destroy_all;
    redis_del(PlayerSongStatCollection._redis_cache_key_for_rbxid(tar_player.rbxid));
    WeeklyLeaderboardParticipation.where(:player_id => tar_player.id).destroy_all;
  };
end
to_process.each { |itr|
  itr_rbxid = itr["rbxid"];
  itr_player = rbxid_to_player[itr_rbxid];
  itr_song_database = songkey_to_songdatabase[itr["songkey"]];
  msg = "Src[%s] BanDay(%s) Name[%s] Age[%s] VIP[%s] Song[%.32s] Diff[%s] ms_stdev[%.2f] perfect_time[%.3s] acc[%.4f]\n" % [
    "mass_ban_v4_mdb",
    Time.now.to_date,
    itr_player.rbxname.ljust(25),
    (Time.now.to_date - itr_player.created_at.to_date).to_i.to_s.ljust(4),
    (itr_player.vip_day > 0).to_s.ljust(5),
    itr_song_database.songname.ljust(30),
    String(itr_song_database.difficulty).ljust(3),
    itr["avg_ms_delta"],
    String(itr["perfect_time"]).ljust(3),
    itr["accuracy"]
  ];
  ban_player_id(itr_rbxid, msg);
  puts msg;
};
puts "deleting(%d) mdb entries" % [to_delete.length];
to_delete.each { |itr|
  mdb_match_end_evt_player().delete_one({"_id":BSON::ObjectId(itr["_id"])});
};
puts "finished"
nil
