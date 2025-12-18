require_dependency 'util'

class ServerStartController < ApplicationController

  def start
		verify_api_password()
    allocid = ServerInstance.count
    @neu_instance = ServerInstance.new()
    @neu_instance.start_time = Time.now.getutc
    @neu_instance.end_time = nil
    @neu_instance.spid = allocid

    if @neu_instance.valid? == false
        render :status => 400, :plain => @neu_instance.errors.full_messages
        return
    end

    @neu_instance.save()

    render :json => {
      "spid" => @neu_instance.spid,
      "start_time" => @neu_instance.start_time,
      "current_day" => get_day_id()
    }
  end

  def end
		verify_api_password()
    if params[:spid].nil? == true
      render :status => 400, :plain => "ERR: needs spid"
      return
    end

    @tar_instance = ServerInstance.find_by(spid: params[:spid])

    if @tar_instance == nil
      render :status => 401, :plain => "ERR: not found"
      return
    end

    if @tar_instance.end_time != nil
      render :status => 402, :plain => "ERR: already terminated"
      return
    end

    @tar_instance.end_time = Time.now.getutc
    @tar_instance.save()

    render :plain => "ok"
  end
end
