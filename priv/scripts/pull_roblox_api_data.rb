require 'net/http';
ActiveRecord::Base.logger.level = 1;
evts = [];
ReportEvent.where(:evtid => 3).where("created_at > ?", Time.now - 3.days).each { |itr_evt|
  evts << itr_evt.param1;
};

while evts.size > 0 do
  itr_id = evts[0]
  urlstr = "https://premiumfeatures.roblox.com/v1/users/%d/validate-membership" % [itr_id];
  url = URI.parse(urlstr);
  http = Net::HTTP.new(url.host, url.port);
  request = Net::HTTP::Get.new(url.request_uri);
  http.use_ssl = true;
  request['Cookie'] = "";
  res = http.request(request);
  if res.body == "true" or res.body == "false" then
    if res.body == "false" then
      player = Player.where(:rbxid => itr_id).first;
      puts "\"%s\",\#%s" % [player.rbxname,player.created_at]
    end
    evts.shift();
  else
    sleep(0.25);
  end
end
nil