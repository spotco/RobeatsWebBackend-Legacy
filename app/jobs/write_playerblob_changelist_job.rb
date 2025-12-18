require_dependency 'util'
require_dependency "mongoutil"

class WritePlayerblobChangelistJob < ApplicationJob
  queue_as :default

	def perform(rbxid, changelist)
		if $mdb_log
			mdb_log_playerblob_changelist(rbxid, changelist)
		end
	end
end