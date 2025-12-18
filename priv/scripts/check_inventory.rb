tar_player = Player.where(:rbxname => "spotco").first;
tar_player.player_owned_materials.each { |itr|
  if itr.count > 0 then
    puts "MaterialID[%s](%d)" % [itr.material_database.name, itr.count]
  end
}
