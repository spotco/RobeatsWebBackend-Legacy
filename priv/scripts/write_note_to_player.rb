playernames = [
"Takkiekunnn"
]

def ban_playername(tar_name)
  Player.where(:rbxname => tar_name).each { |tar_player|
    tar_player.notes = "IGNORE/NOUNBAN discord report boosting LIPXDTH (LB), involved in exploit discord"
    tar_player.save();
  }
end

ActiveRecord::Base.logger.level = 1
playernames.each {|itr|
  ban_playername(itr)
  puts("Wrote(%s)"%[itr])
}