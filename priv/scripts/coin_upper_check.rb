ActiveRecord::Base.logger.level = 1
Player.where("coin_currency > 100000").where(:banned => false).where("updated_at > ?",2.weeks.ago).where("created_at > ?",5.day.ago).order(coin_currency: :desc).each { |tar_player|
  print("name(%s)[%d] coins(%d)\n" % [tar_player.rbxname,tar_player.rbxid, tar_player.coin_currency])
};
nil
