Rails.application.routes.draw do
  # ----- game APIs
  match '/server_start/start', :via => [:get,:post], :to => 'server_start#start'
  match '/server_start/end', :via => [:post], :to => 'server_start#end' # spid

  match '/player_stats/login_evt', :via => [:post], :to => 'player_stats#login_evt'

	match '/playerblob/sync_blob', :via => [:post], :to => 'playerblob#sync_blob'
  match '/playerblob/sync_blob_guild_data_only', :via => [:post], :to => 'playerblob#sync_blob_guild_data_only'
  match '/playerblob/sync_blob_ab', :via => [:post], :to => 'playerblob#sync_blob_ab'
  
  match '/playerblob/get_blob', :via => [:post], :to => 'playerblob#get_blob'
  match '/playerblob/get_blob_guild_data_only', :via => [:post], :to => 'playerblob#get_blob_guild_data_only'

  match '/song_info/update', :via => [:post], :to => 'song_info#update' # update
	match '/song_info/song_pack_update', :via => [:post], :to => 'song_info#song_pack_update'
  match '/error/evt', :via => [:post], :to => 'report_evt#evt' #spid, evtid

  match '/gear_info/update', :via => [:post], :to => 'equipment#update'
  match '/crafting_info/update', :via => [:post], :to => 'crafting#info_update'
  match '/title/update', :via => [:post], :to => 'title#info_update'
	match '/dance/update', :via => [:post], :to => 'dance#info_update'

	match '/player_song_stats/get', :via => [:get, :post], :to => 'player_song_stats#get'
	match '/player_song_stats/get_rank', :via => [:get, :post], :to => 'player_song_stats#get_rank'
	match '/player_song_stats/batch_write_song_play', :via => [:post], :to => 'player_song_stats#batch_write_song_play'

  match '/server_stats/update_server_stats', :via => [:post], :to => 'server_stats#update_server_stats'

  # ----- errorreport APIs
  match '/errorreport/client', :via => [:post], :to => 'errorreport#error_client'
  match '/errorreport/server', :via => [:post], :to => 'errorreport#error_server'
	match '/errorreport/serverweb', :via => [:post], :to => 'errorreport#error_server_web'
  match '/errorreport/clear', :via => [:get], :to => 'errorreport#clear'
  match '/errorreport/get_client_errors', :via => [:get], :to => 'errorreport#get_client_errors'
  match '/errorreport/get_server_errors', :via => [:get], :to => 'errorreport#get_server_errors'
	match '/errorreport/get_web_errors', :via => [:get], :to => 'errorreport#get_web_errors'
	match '/errorreport/clear_web_errors', :via => [:get], :to => 'errorreport#clear_web_errors'
	match '/errorreport/get_serverweb_errors', :via => [:get], :to => 'errorreport#get_serverweb_errors'
  match '/errors', :via => [:get], :to => 'errorreport#show'

  # ----- news APIs
  match '/news/get', :via => [:get,:post], :to => 'news#get'
  match '/news/write', :via => [:post], :to => 'news#write'

  # ----- test APIs
  match '/test', :via => [:get,:pos], :to => 'application#test'
  match '/player_stats/get_login_evts', :via => [:get,:post], :to => 'player_stats#get_login_evts' #rbxid

  # ----- stats APIs
  match '/stats/player_logins', :via => [:get], :to => 'stats#player_logins'
  match '/stats/new_users', :via => [:get], :to => 'stats#new_users'
  match '/stats/matches_started', :via => [:get], :to => 'stats#matches_started'
  match '/stats/load_disconnects', :via => [:get], :to => 'stats#load_disconnects'
  match '/stats/multiplayer_pct', :via => [:get], :to => 'stats#multiplayer_pct'
	match '/stats/leavers_avg', :via => [:get], :to => 'stats#leavers_avg'
  match '/stats/currency_purchase', :via => [:get], :to => 'stats#currency_purchase'
  match '/stats/shop_sales', :via => [:get], :to => 'stats#shop_sales'
  match '/stats/shop_sales_spent', :via => [:get], :to => 'stats#shop_sales_spent'
  match '/stats/web_performance', :via => [:get], :to => 'stats#web_performance'
  match '/stats/db_size', :via => [:get], :to => 'stats#db_size'
  match '/stats/db_table_sizes', :via => [:get], :to => 'stats#db_table_sizes'
	match '/stats/redis_info', :via => [:get], :to => 'stats#get_redis_info'
  match '/stats/do_redis_status_test', :via => [:get], :to => 'stats#do_redis_status_test'
  match '/stats/do_db_replication_status_test', :via => [:get], :to => 'stats#do_db_replication_status_test'
  match '/stats/do_db_size_test', :via => [:get], :to => 'stats#do_db_size_test'

  match '/server_stats', :via => [:get], :to => 'server_stats#view'
  match '/server_stats/get_active_server_info', :via => [:get], :to => 'server_stats#get_active_server_info'

  # ----- shop APIs
  match '/day', :via => [:get,:post], :to => 'application#get_day'
  match '/day_info', :via => [:get,:post], :to => 'application#get_day_info'
  match '/shop/create_sales', :via => [:post], :to => 'sales#create_sales'
  match '/shop/get_sales', :via => [:get,:post], :to => 'sales#get_sales'

  match '/shop/create_gear_sales', :via => [:post], :to => 'sales#create_gear_sales'
  match '/shop/get_gear_sales', :via => [:get,:post], :to => 'sales#get_gear_sales'
	
  match '/shop/create_dance_sales', :via => [:post], :to => 'sales#create_dance_sales'
  match '/shop/get_dance_sales', :via => [:get,:post], :to => 'sales#get_dance_sales'

	# ----- mission APIs
	match '/mission/daily/create', :via => [:post], :to => 'mission#create_daily'
  match '/mission/weekly/create', :via => [:post], :to => 'mission#create_weekly'
	match '/mission/get', :via => [:get, :post], :to => 'mission#get'

	# ----- WebNPC APIs
	match '/webnpc/create', :via => [:post], :to => 'web_npc#create'
	match '/webnpc/get', :via => [:get, :post], :to => 'web_npc#get'
	match '/webnpc/visit', :via => [:post], :to => 'web_npc#visit'
	match '/webnpc/get_visited', :via => [:post], :to => 'web_npc#get_visited'

	match '/webnpc/get_unmoderated', :via => [:get, :post], :to => 'web_npc#get_unmoderated'
	match '/webnpc/batch_moderate_action', :via => [:post], :to => 'web_npc#batch_moderate_action'
	match '/webnpc', :via => [:get], :to => 'web_npc#display'
	
	match '/webnpc/get_player_webnpcs', :via => [:get, :post], :to => 'web_npc#get_player_webnpcs'
	match '/webnpc/increment_like_count', :via => [:post], :to => 'web_npc#increment_like_count'
	match '/webnpc/increment_comment_count', :via => [:post], :to => 'web_npc#increment_comment_count'
	match '/webnpc/set_disable_comments', :via => [:post], :to => 'web_npc#set_disable_comments'

  # ----- liveops APIs
  match '/liveops/get_data', :via => [:get], :to => 'liveops#get_data'
  match '/liveops', :via => [:get], :to => 'liveops#liveops_view'
  match '/liveops/get_day_event', :via => [:get,:post], :to => 'liveops#get_day_event'
	match '/liveops/create_day_event', :via => [:post], :to => 'liveops#create_day_event'

  # ----- song view APIs
  match '/songstats', :via => [:get], :to => 'song_stats#song_stats_view'
  match '/songstats/get_playcount_list', :via => [:get], :to => 'song_stats#get_playcount_list'

	# ----- score stats APIs
	match '/scorestats', :via => [:get], :to => 'song_stats#score_stats_view'
	match '/scorestats/get_song_stats', :via => [:get], :to => 'song_stats#get_song_stats'
  
  # ----- leaderboard liveops apis
  match '/leaderboards/create', :via => [:post], :to => 'weekly_leaderboard#create'
  match '/leaderboards/liveops_get', :via => [:get,:post], :to => 'weekly_leaderboard#liveops_get'
  
  # ----- leaderboard game APIs
  match '/leaderboards/get_info', :via => [:post], :to => 'weekly_leaderboard#get_info'
  match '/leaderboards/get_player_info', :via => [:post], :to => 'weekly_leaderboard#get_player_info'
  match '/leaderboards/player_enter_leaderboard', :via => [:post], :to => 'weekly_leaderboard#player_enter_leaderboard'
  match '/leaderboards/player_get_pending_rewards', :via => [:get,:post], :to => 'weekly_leaderboard#player_get_pending_rewards'
  match '/leaderboards/player_claim_rewards', :via => [:post], :to => 'weekly_leaderboard#player_claim_rewards'
  match '/leaderboards/get_player_participation_count', :via => [:post], :to => 'weekly_leaderboard#get_player_participation_count'
  match '/leaderboards/get_player_week_entered_leaderboards', :via => [:post], :to => 'weekly_leaderboard#get_player_week_entered_leaderboards'
	
	match '/challengepass/get', :via => [:get,:post], :to => 'challenge_pass#get'
	match '/challengepass/write', :via => [:post], :to => 'challenge_pass#write'
	
	# ----- guild APIs
	match '/guild/create', :via => [:post], :to => 'guild#create'
	match '/guild/get_data', :via => [:post], :to => 'guild#get_data'
	match '/guild/update_info', :via => [:post], :to => 'guild#update_info'
	match '/guild/edit_member_rank', :via => [:post], :to => 'guild#edit_member_rank'
	match '/guild/change_name', :via => [:post], :to => 'guild#change_name'
	match '/guild/remove_member', :via => [:post], :to => 'guild#remove_member'
	match '/guild/add_member', :via => [:post], :to => 'guild#add_member'
	match '/guild/add_star_currency', :via => [:post], :to => 'guild#add_star_currency'
	match '/guild/create_guild_week_contribution_entry', :via => [:post], :to => 'guild#create_guild_week_contribution_entry'
	match '/guild/get_global_contribution_leaderboard', :via => [:get,:post], :to => 'guild#get_global_contribution_leaderboard'
	match '/guild/get_previous_week_contribution_leaderboard', :via => [:get,:post], :to => 'guild#get_previous_week_contribution_leaderboard'
	match '/guild/get_contribution_leaderboard_status', :via => [:get,:post], :to => 'guild#get_contribution_leaderboard_status'
	match '/guild/add_bonus_entry', :via => [:post], :to => 'guild#add_bonus_entry'
	match '/guild/change_recruitment_state', :via => [:post], :to => 'guild#change_recruitment_state'
	
	# ----- collection
	match '/collection/register_to_leaderboard', :via => [:post], :to => 'collection#register_to_leaderboard'
	match '/collection/check_leaderboard_ranks', :via => [:post], :to => 'collection#check_leaderboard_ranks'
	
	# ----- moderation APIs
	match '/moderation', :via => [:get], :to => 'moderation#moderation_view'
	match '/moderation/get_playerblob', :via => [:get], :to => 'moderation#get_playerblob'
  match '/moderation/apply_change', :via => [:post], :to => 'moderation#apply_change'
  match '/moderation/get_log', :via => [:get], :to => 'moderation#get_log'
	match '/moderation/get_mdb_history', :via => [:get], :to => 'moderation#get_mdb_history'
	
  # ----- website APIs
	#match '/perftest', :via => [:get], :to => 'application#perftest'
  match '/status', :via => [:get,:post], :to => "application#status"
  match '/stats', :via => [:get], :to => 'stats#display'
  match '/webstats', :via => [:get], :to => 'stats#webstats'
	match '/', :via => [:get], :to => 'application#home'
end
