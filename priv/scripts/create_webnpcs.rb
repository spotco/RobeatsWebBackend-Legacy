tar_rbxid = 4631531021
purchase_tiers = [1,2,3]
create_count = 150
dance_ids = (1..225).to_a

player = Player.where(:rbxid => tar_rbxid).first

for i in 1..create_count
    purchase_tier = purchase_tiers.sample
    dance_id = dance_ids.sample
    message = "Player(%s) Time(%s) Ct(%d) Dance(%d)" % [player.rbxname, Time.now.to_s, i, dance_ids.sample]
	message = message + (0...rand(64)).map { ('a'..'z').to_a[rand(26)] }.join
    
    neu_webnpc = WebNpc.new()
    neu_webnpc.purchase_tier = purchase_tier
    neu_webnpc.unfiltered_message = message
    neu_webnpc.filtered_message = message
    neu_webnpc.approved = true
    neu_webnpc.blocked = false
    neu_webnpc.player = player
    neu_webnpc.dance_id = dance_id
    
    if neu_webnpc.valid? == false
        throw neu_webnpc.errors.full_messages
    end
    
    neu_webnpc.save()
end