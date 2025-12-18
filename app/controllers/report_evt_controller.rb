require_dependency 'util'

class ReportEvtController < ApplicationController

	def evt
		verify_api_password()
		if params[:evtid].nil? == true
			render :status => 400, :plain => "ERR: needs evtid"
			return
		end
		
		ReportEvtController.write_evt(params[:evtid], params[:param1], params[:param2], params[:errstr])

		render :plain => "ok"
	end
	
	def self.write_evt(evtid, param1, param2, errstr)
		if $write_reportevt_enabled
			WriteReportEvtJob.perform_later(evtid, param1, param2, errstr)
		end
		return true
	end
end
