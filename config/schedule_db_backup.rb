require 'rubygems'

set :environment, "staging"
set :output, {:error => "log/cron_error_log.log", :standard => "log/cron_log.log"}

set :job_template, "bash -l -c ':job'"
job_type :rbtask, 'cd :path && bundle exec :task :output'

#9am EST
every 1.day, :at => '1pm' do
	rbtask "rake rb_tasks:create_and_upload_db_backup"
end