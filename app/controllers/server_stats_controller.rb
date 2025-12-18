require_dependency 'redisutil'

class ServerStatData

  @@EXPIRE_TIME = 3.hours

  def initialize(data_str)
    data = JSON.parse(data_str)
    @SPID = data["SPID"]
    @DataSend = data["DataSend"]
    @DataReceive = data["DataReceive"]
    @PhysicsSend = data["PhysicsSend"]
    @PhysicsReceive = data["PhysicsReceive"]
    @Memory = data["Memory"]
    @WebFailureCount = data["WebFailureCount"]
    @Players = data["Players"]
    @SPRemoteEventSend = {}
    data["SPRemoteEventSend"].each { |k,v|
      @SPRemoteEventSend[k.to_i] = v
    }
    @SPRemoteEventReceive = {}
    data["SPRemoteEventReceive"].each { |k,v|
      @SPRemoteEventReceive[k.to_i] = v
    }
  end

  def spid
    return @SPID
  end

  def self.SPID_TO_REDISKEY(spid)
    return "server_stat_data(%d)" % (spid)
  end

  def store_to_redis()
    redis_set(ServerStatData.SPID_TO_REDISKEY(@SPID), self.to_json(), @@EXPIRE_TIME)
  end

  def self.get_from_redis_for_spid(spid)
    json = redis_get(ServerStatData.SPID_TO_REDISKEY(spid))
    if json.nil? then return nil end
    return ServerStatData.new(json)
  end
end

class ServerStatsController < ApplicationController

  def update_server_stats()
    verify_api_password()
    if params[:data].nil?
      throw "ERR: needs data"
    end

    data = ServerStatData.new(params[:data])
    tar_server = ServerInstance.where(:spid => data.spid()).first
    if tar_server.nil?
      return
    end

    tar_server.updated_at = Time.now
    tar_server.save()

    data.store_to_redis()

    render :plain => "ok"
  end

  def get_active_server_info()
    active_servers = ServerInstance.where(:end_time => nil).where("updated_at > ?", Time.now - 3.hours)
    rtv = []
    active_servers.each { |itr_server|
      stat_data = ServerStatData.get_from_redis_for_spid(itr_server.spid)
      if stat_data.nil? then next end
      rtv << {
        :spid => itr_server.spid,
        :created_at => (Time.now - itr_server.created_at).to_i,
        :updated_at => (Time.now - itr_server.updated_at).to_i,
        :data => JSON.parse(stat_data.to_json)
      }
    }
    render :json => rtv
  end

  def view()
    render :template => "server_stats"
  end

end
