COUNT = 500
(1..COUNT).each { |i|
	neu_player = Player.new()
	neu_player.rbxid = i + 1
	neu_player.rbxname = "player_%d" % (i)
	neu_player.save()
}
