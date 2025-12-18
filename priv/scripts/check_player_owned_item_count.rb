tar_player = Player.where(:rbxid => 106053339).first;
tar_player.player_owned_materials.each { |owned_material|
  if owned_material.count > 50
    puts "[%d] <%s> ==> %d" % [owned_material.material_database.material_id, owned_material.material_database.name, owned_material.count]
  end
};
tar_player.marketplace_sales.each { |sale|
  puts "<MKT>[%d] <%s> ==> %d Price(%d)" % [sale.material_database.material_id, sale.material_database.name, sale.count, sale.price]
};
nil