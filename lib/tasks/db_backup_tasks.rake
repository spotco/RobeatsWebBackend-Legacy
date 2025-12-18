require 'rubygems'

namespace :rb_tasks do
	
	def log(msg)
		puts(msg)
		Rails.logger.info(msg)
	end
	
	def create_db_backup
		log("[create_db_backup] Creating db backup  at #{Time.now}...")
		%x[sh cmds/db_backup.sh]
		log("[create_db_backup] db backup completed at #{Time.now}")
	end
	
	def upload_db_backup
		month = Time.now.month
		day = Time.now.day
		log("[upload_db_backup] uploading backup #{month}_#{day}...")
		system("sh cmds/ftp_upload_db_backup.sh #{month} #{day}")
		log("[upload_db_backup] uploaded backup #{month}_#{day} at #{Time.now}")
	end
	
	desc "clear_log_folder"
	task :clear_log_folder => :environment do
		Dir.glob('log/*.log') { |item|
			File.open(item, 'w') {
				|file| file.truncate(0)
			}
		}
		log("[clear_log_folder] cleared log folder at #{Time.now}")
	end
	
	task :create_and_upload_db_backup => :environment do
		create_db_backup()
		sleep(30.seconds)
		upload_db_backup()
	end
	
	task :db_basebackup => :environment do
		system("sh cmds/db_basebackup.sh")
	end
	
	task :db_basebackup_restore => :environment do
		if File.exist?('/home/ec2-user/RBXLRhythmWeb/staging') then
			system("sh cmds/db_basebackup_restore.sh")
		else
			throw "db_basebackup_restore staging config does not exist"
		end
	end
	
	task :redis_check_status => :environment do
		pss_ok = false
		begin
			$redis_pss.ping
			pss_ok = true
		rescue
		end
		if pss_ok != true then
			system("sh cmds/redis_pss_start.sh")
			system("sh cmds/write_to_log.sh \"%s\"" % ["redis_check_status redis_pss_start"])
		end
		
		appmain_ok = false
		begin
			$redis.ping
			appmain_ok = true
		rescue
		end
		if appmain_ok != true then
			system("sh cmds/redis_start.sh")
			system("sh cmds/write_to_log.sh \"%s\"" % ["redis_check_status redis_start"])
		end
	end
	
end