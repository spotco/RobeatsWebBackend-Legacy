require 'rubygems'

set :environment, "production"
set :output, {:error => "log/cron_error_log.log", :standard => "log/cron_log.log"}

set :job_template, "bash -l -c ':job'"
job_type :rbtask, 'cd :path && bundle exec :task :output'

#8am GMT -> 4am EST
# every 1.day, :at => '9am' do
# 	rbtask "rake rb_tasks:db_basebackup"
# end

# every :sunday, :at => '7am' do
# 	rbtask "rake rb_tasks:clear_log_folder"
# end
# 
# every :sunday, :at => '6am' do
# 	rbtask "rake rb_tasks:clean_old_match_evt"
# end

# every 1.hours do
# 	rbtask "rake rb_tasks:redis_check_status"
# end