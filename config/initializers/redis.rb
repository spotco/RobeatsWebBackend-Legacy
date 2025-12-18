$redis = Redis::Namespace.new("RBXLRhythmWeb", :redis => Redis.new(
	host: Rails.application.config.redis_addr, 
	port: 6379, 
	password: ''
))
$redis_pss = Redis::Namespace.new("PSS", :redis => Redis.new(
	host: Rails.application.config.redis_pss_addr, 
	port: 6380, 
	password: ''
))