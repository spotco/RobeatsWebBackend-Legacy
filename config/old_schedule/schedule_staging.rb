require 'rubygems'

set :environment, "staging"
set :output, {:error => "log/cron_error_log.log", :standard => "log/cron_log.log"}

set :job_template, "bash -l -c ':job'"
job_type :rbtask, 'cd :path && bundle exec :task :output'

#7am EST
# every 1.day, :at => '11am' do
# 	rbtask "rake rb_tasks:db_basebackup_restore"
# end

#9am EST
# every 1.day, :at => '1pm' do
# 	rbtask "rake rb_tasks:create_and_upload_db_backup"
# end

# every :sunday, :at => '7am' do
# 	rbtask "rake rb_tasks:clear_log_folder"
# end
