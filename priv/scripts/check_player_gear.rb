ActiveRecord::Base.logger.level = 1;
tar_player = Player.where(:rbxid => 103972519).first;
puts "Player(%d)[%s] Gear..." % [tar_player.rbxid, tar_player.rbxname];
tar_player.player_equipment_inventory_elements.order("ownedid ASC").each { |itr_equipment|
    puts "\t%sOwnedid(%d) Gear: %s (+%d) Boost(ID:%s,Used:%s)" % [
        itr_equipment.player_equipped_elements.count > 0 ? "[EQUIPPED] " : "",
        itr_equipment.ownedid,
        itr_equipment.equipment_database.name,
        itr_equipment.player_equipment_inventory_element_upgrades.count,
        itr_equipment.boost_used_id,
        itr_equipment.boost_used_count
    ];
    itr_equipment.player_equipment_inventory_element_upgrades.order("index ASC").each { |itr_upgrade|
        puts "\t\t%d ID(%d) %s" % [
            itr_upgrade.index, 
            itr_upgrade.upgrade_database.upgrade_id,
            itr_upgrade.upgrade_database.name
        ]
    };
};
nil