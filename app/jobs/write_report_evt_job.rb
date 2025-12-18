require_dependency 'util'
require_dependency "mongoutil"

class WriteReportEvtJob < ApplicationJob
  queue_as :default

	def perform(evtid, param1, param2, errstr)
		neu_evt = ReportEvent.new()
		neu_evt.evtid = evtid
		neu_evt.param1 = param1
		neu_evt.param2 = param2
		neu_evt.errstr = errstr
		
		if $mdb_log
			mdb_log_report_event(evtid.to_i, param1.to_i, param2.to_i, errstr.to_s)
		else
			neu_evt.save()
		end
	end
end