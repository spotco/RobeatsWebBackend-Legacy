ActiveRecord::Base.logger.level = 1;
[21,22,23].map { |itr_materialdb_id|
  itr_materialdb_dbid = MaterialDatabase.material_id_to_dbid(itr_materialdb_id)
  PlayerOwnedMaterial.where(:material_database_id => itr_materialdb_dbid).where("count > 75").order(count: :desc).each { |itr_player_owned_material|
    if itr_player_owned_material.player.banned != true
      print("Player[%s] Owns[%s](%d)\n" % [itr_player_owned_material.player.rbxname, itr_player_owned_material.material_database.name, itr_player_owned_material.count])
    end
  }
};
nil