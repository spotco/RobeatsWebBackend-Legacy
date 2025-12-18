ActiveRecord::Base.logger.level = 1
require_dependency "util"
(1..get_month()).each{|month_id|
    dance_items = ChallengePassItem.where(:month_id => month_id, :reward_type => 10);
    material_items = ChallengePassItem.where(:month_id => month_id, :reward_type => 13);
    if dance_items.size > 0 or material_items.size > 0 then
        puts "month: %d" % [month_id]
        dance_items.each{|item|
            dance_database = DanceDatabase.where(:dance_id => item.reward_id).first;
            puts "\tDance(%d)[%s]" % [dance_database.dance_id, dance_database.name];
        };
        material_items.each{|item|
            material_database = MaterialDatabase.where(:material_id => item.reward_id).first;
            if material_database.material_type == 2 then
                puts "\tIcon(%d)[%s]" % [material_database.material_id, material_database.name];
            end
        }
    end
};
nil