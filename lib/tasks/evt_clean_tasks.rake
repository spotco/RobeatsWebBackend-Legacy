require 'rubygems'

namespace :rb_tasks do
  desc "clean_old_match_evt"
  task :clean_old_match_evt => :environment do
    def remove_from_table(table_name, time)
      puts("begin remove_from_table(%s,%s)" % [table_name, time])
      
      %x{SPLOG_FILE="/home/ec2-user/RBXLRhythmWeb/public/splog.txt"\ndate >> $SPLOG_FILE}
      %x{SPLOG_FILE="/home/ec2-user/RBXLRhythmWeb/public/splog.txt"\necho "begin remove_from_table(#{table_name},#{time})" >> $SPLOG_FILE}
      where = " WHERE created_at < (DATE '%s' - INTERVAL '14 days')" % [time]
      limit = " LIMIT 10000"
      while true do
        count = ActiveRecord::Base.connection.execute("SELECT id FROM " + table_name + where + limit).count()
        if count == 0 then
          break
        end
        ActiveRecord::Base.connection.execute("DELETE FROM " + table_name + " WHERE id = ANY (array(SELECT id FROM " + table_name + where + limit + "))")
        sleep(0.05)
      end
      
      %x{SPLOG_FILE="/home/ec2-user/RBXLRhythmWeb/public/splog.txt"\ndate >> $SPLOG_FILE}
      %x{SPLOG_FILE="/home/ec2-user/RBXLRhythmWeb/public/splog.txt"\necho "vaccum #{table_name}..." >> $SPLOG_FILE}
      ActiveRecord::Base.connection.execute("VACUUM " + table_name)
    end
    
    time = Time.now.iso8601
    puts "beginning clean_old_match_evt..."
    %x{SPLOG_FILE="/home/ec2-user/RBXLRhythmWeb/public/splog.txt"\ndate >> $SPLOG_FILE}
    %x{SPLOG_FILE="/home/ec2-user/RBXLRhythmWeb/public/splog.txt"\necho "beginning clean_old_match_evt..." >> $SPLOG_FILE}
    remove_from_table("match_end_evt_players", time)
    remove_from_table("match_end_evts", time)
    remove_from_table("match_start_evt_players", time)
    remove_from_table("match_start_evts", time)
    remove_from_table("player_login_events", time)
    
    %x{SPLOG_FILE="/home/ec2-user/RBXLRhythmWeb/public/splog.txt"\ndate >> $SPLOG_FILE}
    %x{SPLOG_FILE="/home/ec2-user/RBXLRhythmWeb/public/splog.txt"\necho "clean_old_match_evt finished!" >> $SPLOG_FILE}
  end
end