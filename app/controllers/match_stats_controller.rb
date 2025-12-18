class MatchStatsController < ApplicationController

  def start_evt
		verify_api_password()
    if params[:players].nil? || params[:songid].nil? || params[:spid].nil? || params[:connections_success].nil? || params[:connections_failure].nil?
      throw "ERR: needs players and songid and spid and connections_success and connections_failure"
    end
    tar_instance = validate_param_spid(params)
    songid = params[:songid]
    songdatabase_element = SongDatabase.get_create_songdatabase(songid)

    neu_match_start_evt = tar_instance.match_start_evts.new()
    neu_match_start_evt.song_database_id = songdatabase_element.id
    neu_match_start_evt.connections_success = params[:connections_success]
    neu_match_start_evt.connections_failure = params[:connections_failure]

    if neu_match_start_evt.valid? == false
        throw neu_match_start_evt.errors.full_messages
    end
		
    neu_match_start_evt.save()

    render :plain => "ok"
  end

  def end_evt
		verify_api_password()
    if params[:players].nil? || params[:songid].nil? || params[:spid].nil? || params[:num_leavers].nil?
      throw "ERR: needs players and songid and spid and num_leavers"
    end
    tar_instance = validate_param_spid(params)
    songid = params[:songid]
    songdatabase_element = SongDatabase.get_create_songdatabase(songid)

    neu_match_end_evt = tar_instance.match_end_evts.new()
    neu_match_end_evt.song_database_id = songdatabase_element.id
		neu_match_end_evt.num_leavers = params[:num_leavers].to_i

    params[:players].each { |itr|
      if itr["rbxid"].nil? || itr["score"].nil? || itr["accuracy"].nil? || itr["naked_score"].nil?
        throw "players must have rbxid & score & rank & perfect_count & great_count & okay_count & miss_count"
      end
      itr_player = Player.get_create_player(itr["rbxid"])

      itr_matchplayer = neu_match_end_evt.match_end_evt_players.new()
      itr_matchplayer.player_id = itr_player.id
      itr_matchplayer.song_database_id = songdatabase_element.id

      itr_matchplayer.score = itr["score"]
      itr_matchplayer.accuracy = itr["accuracy"]
			if Float(itr["naked_score"]) == 0
				itr_matchplayer.naked_score = 0
			else
      	itr_matchplayer.naked_score = Float(itr["score"]) / Float(itr["naked_score"])
			end

      if itr_matchplayer.valid? == false
        render :status => 400, :plain => itr_matchplayer.errors.full_messages
        return
      end
      itr_matchplayer.save()
    }

    neu_match_end_evt.save()

    render :plain => "ok"
  end

end
