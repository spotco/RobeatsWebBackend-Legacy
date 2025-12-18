require_dependency 'util'
require_dependency 'redisutil'
require_dependency 'player_song_stat_redis'

class StatsController < ApplicationController
  def display
    render :template => "stats"
  end

  def webstats
    render :template => "webstats"
  end

  def player_logins
    rtv = []

    for i in (0..7).reverse_each do
      start_time = (Time.now.utc - i.day).beginning_of_day
      end_time = (Time.now.utc - i.day).end_of_day

      rtv << {
        :day => (Time.now.utc - i.day).to_date,
        :count => PlayerLoginEvent.where("created_at BETWEEN ? AND ?",start_time,end_time).count
      }
    end

    render :json => rtv
  end

  def new_users
    rtv = []

    for i in (0..7).reverse_each do
      start_time = (Time.now.utc - i.day).beginning_of_day
      end_time = (Time.now.utc - i.day).end_of_day

      rtv << {
        :day => (Time.now.utc - i.day).to_date,
        :count => Player.where("created_at BETWEEN ? AND ?",start_time,end_time).count
      }
    end

    render :json => rtv
  end

  def matches_started
    rtv = []

    for i in (0..7).reverse_each do
      start_time = (Time.now.utc - i.day).beginning_of_day
      end_time = (Time.now.utc - i.day).end_of_day

      rtv << {
        :day => (Time.now.utc - i.day).to_date,
        :count => MatchStartEvt.where("created_at BETWEEN ? AND ?",start_time,end_time).count
      }
    end

    render :json => rtv
  end

  def top_songs
    rtv = []

    for i in (0..7).reverse_each do
      start_time = (Time.now.utc - i.day).beginning_of_day
      end_time = (Time.now.utc - i.day).end_of_day

      day_count = []
      SongDatabase.all.each { |itr_songdatabase|
        count = itr_songdatabase.match_start_evts.where("created_at BETWEEN ? AND ?",start_time,end_time).count
        day_count << {
          :songid => itr_songdatabase.songid,
          :songname => itr_songdatabase.songname,
          :count => count
        }
      }
      day_count.sort_by {|obj| obj[:count] }

      rtv << {
        :day => (Time.now.utc - i.day).to_date,
        :counts => day_count
      }
    end

    render :json => rtv
  end

  # def load_disconnects
  #   rtv = []
  # 
  #   for i in (0..7).reverse_each do
  #     start_time = (Time.now.utc - i.day).beginning_of_day
  #     end_time = (Time.now.utc - i.day).end_of_day
  # 
  #     day_matches = MatchStartEvt.where("created_at BETWEEN ? AND ?",start_time,end_time).where("match_start_evt_players_count > 1")
  # 
  #     rtv << {
  #       :day => (Time.now.utc - i.day).to_date,
  #       :day_total => day_matches.sum(:connections_success) + day_matches.sum(:connections_failure),
  #       :day_failures => day_matches.sum(:connections_failure)
  #     }
  #   end
  # 
  #   render :json => rtv
  # end

  def server_failtoload_evt
    rtv = []

    for i in (0..7).reverse_each do
      start_time = (Time.now.utc - i.day).beginning_of_day
      end_time = (Time.now.utc - i.day).end_of_day

      report_evts = ReportEvent.where("evtid = ?",1).where("created_at BETWEEN ? AND ?",start_time,end_time)

      rtv << {
        :day => (Time.now.utc - i.day).to_date,
        :count => report_evts.count
      }
    end

    render :json => rtv
  end

  def server_matchmakingfail_evt
    rtv = []

    for i in (0..7).reverse_each do
      start_time = (Time.now.utc - i.day).beginning_of_day
      end_time = (Time.now.utc - i.day).end_of_day

      day_report_evts = ReportEvent.where("created_at BETWEEN ? AND ?",start_time,end_time)

      rtv << {
        :day => (Time.now.utc - i.day).to_date,
        :ClientRequestGameSlot_GetPlayerGameInstanceNotNull => day_report_evts.where("evtid = ?",700).count,
        :ClientRequestGameSlot_RequestSlotForIdFail => day_report_evts.where("evtid = ?",701).count,
        :ClientNotifyLeaveMatchmaking_GetPlayerGameInstanceIsNull => day_report_evts.where("evtid = ?",702).count,
        :RequestSlotForId_NotJoinable => day_report_evts.where("evtid = ?",703).count,
        :ClientRequestGameSlot_RequestSlotForId_CannotFindPlayer => day_report_evts.where("evtid = ?",704).count
      }
    end

    render :json => rtv
  end

  def multiplayer_pct
    rtv = []

    for i in (0..7).reverse_each do
      start_time = (Time.now.utc - i.day).beginning_of_day
      end_time = (Time.now.utc - i.day).end_of_day

      day_matches = MatchEndEvt.where("created_at BETWEEN ? AND ?",start_time,end_time)

      rtv << {
        :day => (Time.now.utc - i.day).to_date,
        :players_1 => day_matches.where("match_end_evt_players_count = 1").count,
        :players_2 => day_matches.where("match_end_evt_players_count = 2").count,
        :players_3 => day_matches.where("match_end_evt_players_count = 3").count,
        :players_4 => day_matches.where("match_end_evt_players_count = 4").count,
      }
    end

    render :json => rtv
  end
	
	def leavers_avg
		rtv = []

    for i in (0..7).reverse_each do
      start_time = (Time.now.utc - i.day).beginning_of_day
      end_time = (Time.now.utc - i.day).end_of_day

      day_matches = MatchEndEvt.where("created_at BETWEEN ? AND ?",start_time,end_time)

			p1_matches = day_matches.where("match_end_evt_players_count = 1")
			p2_matches = day_matches.where("match_end_evt_players_count = 2")
			p3_matches = day_matches.where("match_end_evt_players_count = 3")
			
			p1_pct = p1_matches.pluck("CAST(num_leavers AS FLOAT) / (match_end_evt_players_count + num_leavers)").mean
			p2_pct = p2_matches.pluck("CAST(num_leavers AS FLOAT) / (match_end_evt_players_count + num_leavers)").mean
			p3_pct = p3_matches.pluck("CAST(num_leavers AS FLOAT) / (match_end_evt_players_count + num_leavers)").mean
			
			if p1_pct.nil? then p1_pct = 0 end
			if p2_pct.nil? then p2_pct = 0 end
			if p3_pct.nil? then p3_pct = 0 end
			
      rtv << {
        :day => (Time.now.utc - i.day).to_date,
				:p1_leave_pct => p1_pct,
				:p2_leave_pct => p2_pct,
				:p3_leave_pct => p3_pct
      }
    end

    render :json => rtv
	end

  def currency_purchase
    rtv = []

    for i in (0..7).reverse_each do
      start_time = (Time.now.utc - i.day).beginning_of_day
      end_time = (Time.now.utc - i.day).end_of_day

      star_currency_purchases = ReportEvent.where("evtid = ?",1001).where("created_at BETWEEN ? AND ?",start_time,end_time)
      coin_currency_purchases = ReportEvent.where("evtid = ?",1002).where("created_at BETWEEN ? AND ?",start_time,end_time)
      starterpack_currency_purchases = ReportEvent.where("evtid = ?",1003).where("created_at BETWEEN ? AND ?",start_time,end_time)

      rtv << {
        :day => (Time.now.utc - i.day).to_date,
        :star1 => star_currency_purchases.where("param1 = ?", 1).count,
        :star2 => star_currency_purchases.where("param1 = ?", 2).count,
        :star3 => star_currency_purchases.where("param1 = ?", 3).count,

        :coin1 => coin_currency_purchases.where("param1 = ?", 1).count,
        :coin2 => coin_currency_purchases.where("param1 = ?", 2).count,
        :coin3 => coin_currency_purchases.where("param1 = ?", 3).count,

        :starterpack => starterpack_currency_purchases.where("param1 = ?", 1).count
      }
    end

    render :json => rtv
  end

  def shop_sales
    rtv = []

    for i in (0..7).reverse_each do
      start_time = (Time.now.utc - i.day).beginning_of_day
      end_time = (Time.now.utc - i.day).end_of_day

      song_shop_sales = ReportEvent.where("evtid = ?",1000).where("created_at BETWEEN ? AND ?",start_time,end_time)
      songmachine_sales = ReportEvent.where("evtid = ?",1004).where("created_at BETWEEN ? AND ?",start_time,end_time)

      itr = {}
      itr[:day] = (Time.now.utc - i.day).to_date
      itr[:songmachine] = songmachine_sales.count

      i=1
      while true do
        sale_sales = song_shop_sales.where("param1 = ?",i)
        if sale_sales.count == 0 then
          break
        end
        itr["sale#{i}"] = sale_sales.count
        i=i+1
      end

      rtv << itr
    end
    render :json => rtv
  end

  def shop_sales_spent
    rtv = []

    current_day = get_day_id()
    for i in (0..7).reverse_each do
      tar_day = current_day - i

      day_sales = SongShopSale.where("day = ?",tar_day)
      spent_amt = 0
      day_sales.each { |sale|
        if sale.price_value != nil && sale.price_type == 0 then
          spent_amt = spent_amt + sale.price_value * sale.song_shop_purchases.count
        end
      }
      rtv << {
        :day => (Time.now.utc - i.day).to_date,
        :coins => spent_amt
      }
    end
    render :json => rtv
  end

  def web_performance
    render :json => @@action_metrics_days
  end

  def db_size
    render :json => @@db_size
  end

  def db_table_sizes
    render :json => @@db_table_sizes
  end
	
	def get_redis_info
		info = redis_info()
		pss_info = pssredis_info()
		render :json => {
			:dev => {
				:used => info["used_memory_human"],
				:max => info["maxmemory_human"],
				:policy => info["maxmemory_policy"],
				:uptime_sec => info["uptime_in_seconds"],
        :connected_slaves => info["connected_slaves"]
			},
			:pss => {
				:used => pss_info["used_memory_human"],
				:max => pss_info["maxmemory_human"],
				:policy => pss_info["maxmemory_policy"],
				:uptime_sec => pss_info["uptime_in_seconds"],
        :connected_slaves => pss_info["connected_slaves"]
			}
		}
	end

	def do_redis_status_test
		rtv = {}
		test_key = "status_test_key";
		status_test_value = time().to_i;
		begin
			$redis.set(test_key, status_test_value);
			redis_get_value = $redis.get(test_key).to_i;
			if redis_get_value == status_test_value then
					rtv[:redis_write] = "OK"
			else
					rtv[:redis_write] = "FAIL"
			end
		rescue Exception => e
			rtv[:redis_write] = "EXCEPTION"
			rtv[:redis_write_exception] = e.message
		end
		
		begin
			$redis_pss.set(test_key, status_test_value);
			redis_get_value = $redis_pss.get(test_key).to_i;
			if redis_get_value == status_test_value then
					rtv[:redis_pss_write] = "OK"
			else
					rtv[:redis_pss_write] = "FAIL"
			end
		rescue Exception => e
			rtv[:redis_pss_write] = "EXCEPTION"
			rtv[:redis_pss_write_exception] = e.message
		end
		render :json => rtv
	end
	
	def do_db_replication_status_test
		render :json => ActiveRecord::Base.connection.execute("select * from pg_stat_replication;").to_a
	end
	
	def do_db_size_test
		rtv = {}
		begin
			Dir[Rails.root.join('app/models/*.rb').to_s].each do |filename|
				begin
					target_model = File.basename(filename, '.rb').camelize.constantize
					next unless target_model.ancestors.include?(ActiveRecord::Base)
					rtv[target_model.name] = target_model.db_size() / 1073741824.0
				rescue
				end
			end
		rescue
		end
		render :json => rtv
	end

end
