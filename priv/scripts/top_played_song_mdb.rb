ActiveRecord::Base.logger.level = 1;
require_dependency "mongoutil"; 
days_ago = 1;
mdb_match_end_evt_player().aggregate([
  {
    '$match' => { 
      created_at: {
        '$gte'=> DateTime.now - days_ago,
        '$lte'=> DateTime.now - (days_ago - 1)
      }
    }
  },
  {
    '$group' => {
      '_id' => "$songkey",
      'play_count' => { '$sum' => 1 }
    }
  },
  {
    '$sort' => { 'play_count' => -1 }
  }
]).first(20).each { |itr|
  puts "%s[%d] count(%d)" % [ SongDatabase.where(:songid => itr["_id"]).first.songname , itr["_id"], itr["play_count"]]
};
nil