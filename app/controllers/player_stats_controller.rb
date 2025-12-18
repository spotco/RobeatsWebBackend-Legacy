require_dependency 'util'

class PlayerStatsController < ApplicationController

  def login_evt
		verify_api_password()
    if params[:rbxid].nil? || params[:rbxname].nil? || params[:spid].nil?
      throw "ERR: needs rbxid and rbxname and spid"
    end

    # Writes rbxname to player (don't remove!!!)
		WritePlayerLoginEvtJob.perform_later(params[:rbxid].to_i, params[:rbxname].to_s)

    render :plain => "ok"
  end

  def get_login_evts
    if params[:rbxid].nil?
      throw "ERR: needs rbxid"
    end
    tar_player = Player.find_by(rbxid: params[:rbxid])
    if tar_player == nil
      throw "ERR: player not found"
    end

    render :json => tar_player.player_login_events
  end
  
end
