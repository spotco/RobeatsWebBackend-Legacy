require_dependency 'util'
require_dependency 'playerblob'
require_dependency 'redisutil'
require_dependency 'player_song_stat_redis'
require_dependency 'audiorank'

$SYM_SONGKEY = :SongKey
$EXPIRE_TIME = 3.hours

class PlayerSongStatCollectionElement
	include AttrAccessorWithDefault
	
	@@syms = [:BestScore, :PlayCount, :BestGrade]
	@@model_prop_to_sym = {
		:best_score => :BestScore,
		:play_count => :PlayCount,
		:best_grade => :BestGrade
	}
	
	def initialize()
		@@syms.each { |itr|
			attr_accessor_with_default itr, 0
		}
	end
	
	def to_json_obj(songkey)
		rtv = {}
		rtv[$SYM_SONGKEY] = songkey 
		@@syms.each { |itr|
			rtv[itr] = self.send(itr)
		}
		return rtv
	end
	
	def load_from_json_obj(json_obj)
		@@syms.each { |itr|
			throw itr if json_obj[itr].nil?
			self.send_write(itr, json_obj[itr])
		}
	end
	
	def load_from_model(model)
		@@model_prop_to_sym.each { |sym_model, sym_self|
			self.send_write(sym_self, model.send(sym_model))
		}
	end
end

class PlayerSongStatCollection
	include AttrAccessorWithDefault
	
	def initialize
		attr_accessor_with_default :SongKeyToStats, {}
	end
	
	def has_songkey(songkey)
		return @SongKeyToStats.key?(songkey)
	end
	
	def add_songkey(songkey)
		if !@SongKeyToStats.key?(songkey)
			@SongKeyToStats[songkey] = PlayerSongStatCollectionElement.new
		end
		return @SongKeyToStats[songkey]
	end
	
	def to_json_str
		rtv = []
		@SongKeyToStats.each { |k,v|
			rtv << v.to_json_obj(k)
		}
		return JSON.dump(rtv)
	end
	
	def load_from_json_str(json_str)
		JSON.parse(json_str, {:symbolize_names => true}).each { |itr|
			songkey = itr[$SYM_SONGKEY]
			add_songkey(songkey).load_from_json_obj(itr)
		}
	end
	
	
	def add_play(rbxid, songkey, score, naked_score, accuracy, grade)
		is_new_best_score = false
		is_new_best_grade = false
		old_score = 0
		old_grade = 0
		
		player_id = Player.player_rbxid_to_playerid(rbxid)
		song_database_id = SongDatabase.songdatabase_id_for_songkey(songkey)
		
		pss_id = nil
		create_new_pss = true
		if has_songkey(songkey) then
			tar_model = PlayerSongStat.where(:player_id => player_id, :song_database_id => song_database_id).first
			if !tar_model.nil? then
				create_new_pss = false
				if score > tar_model.best_score then
					old_score = tar_model.best_score
					tar_model.best_score = score
					tar_model.best_score_time = DateTime.now
					tar_model.best_naked_score = naked_score
					tar_model.best_score_accuracy = accuracy
					
					is_new_best_score = true
				end
				
				grade_index = audio_rank_to_index(grade)
				best_grade_index = audio_rank_to_index(tar_model.best_grade)
				
				if grade_index > best_grade_index then
					old_grade = tar_model.best_grade
					tar_model.best_grade = grade
					is_new_best_grade = true
				end
				tar_model.play_count += 1
				tar_model.save()
				pss_redis_del(key_pssredis_id_nil_for_songdatabase_id_player_id(song_database_id,player_id))
				add_songkey(songkey).load_from_model(tar_model)
				pssredis_add_playersongstat_sorted_score(player_id, tar_model.id, song_database_id, tar_model.best_score)
				pss_id = tar_model.id
			end
		end
		
		if create_new_pss then
			neu_stat = PlayerSongStat.new({
				:best_score => score,
				:play_count => 1,
				:best_grade => grade,
				:best_score_time => DateTime.now,
				:best_naked_score => naked_score,
				:best_score_accuracy => accuracy,
			})
			neu_stat.player_id = player_id
			neu_stat.song_database_id = song_database_id
			if !neu_stat.valid?
				throw neu_stat.errors.full_messages
			end
			neu_stat.save()
			pss_redis_del(key_pssredis_id_nil_for_songdatabase_id_player_id(song_database_id,player_id))
			add_songkey(songkey).load_from_model(neu_stat)
			
			is_new_best_score = true
			is_new_best_grade = true
			pssredis_add_playersongstat_sorted_score(player_id, neu_stat.id, song_database_id, score)
			pss_id = neu_stat.id
		end
		
		redis_set(PlayerSongStatCollection._redis_cache_key_for_rbxid(rbxid), self.to_json_str(), $EXPIRE_TIME)
		
		if !pss_id.nil? then
			song_database = SongDatabase.where(:id => song_database_id).first
			if !song_database.nil? then
				if song_database.max_score < score then
					song_database.max_score = score
					song_database.max_score_player_song_stat_id = pss_id
				end
				if song_database.naked_max_score < naked_score then
					song_database.naked_max_score = naked_score
					song_database.naked_max_score_player_song_stat_id = pss_id
				end
				song_database.save()
			end
		end
		
		return is_new_best_score, is_new_best_grade, old_score, old_grade
	end
	
	def get_write_response_data(rbxid, songkey, is_new_best_score, is_new_best_grade, old_score, old_grade)
		if $pss_enabled == true then
			player_id = Player.player_rbxid_to_playerid(rbxid)
			song_database_id = SongDatabase.songdatabase_id_for_songkey(songkey)
			
			derived_rank = 0
			derived_total_play_count = 0
			if is_new_best_score then
				derived_stat = PlayerSongStat.get_ranked_playersongstat(song_database_id, player_id)
				throw "derived stat calc no model" if derived_stat.nil?
				throw "derived stat val nil" if derived_stat.rank.nil? || derived_stat.total_count.nil?
				derived_rank  = derived_stat.rank
				derived_total_play_count = derived_stat.total_count
			end
			
			cached_stat = add_songkey(songkey)
			return {
				:PlayerId => rbxid,
				:SongKey => songkey,
				:IsNewBestScore => is_new_best_score,
				:IsNewBestGrade => is_new_best_grade,
				:BestScore => cached_stat.BestScore,
				:BestGrade => cached_stat.BestGrade,
				:OldScore => old_score,
				:OldGrade => old_grade,
				:PlayCount => cached_stat.PlayCount,
				:TotalCount => derived_total_play_count,
				:Rank => derived_rank
			}
		else
			return {
				:PlayerId => rbxid,
				:SongKey => songkey,
				:IsNewBestScore => false,
				:IsNewBestGrade => false,
				:BestScore => 0,
				:BestGrade => 0,
				:OldScore => 0,
				:OldGrade => 0,
				:PlayCount => 0,
				:TotalCount => 0,
				:Rank => -1
			}
		end
	end
	
	def self.create_from_stored_for_rbxid(rbxid)		
		rtv = PlayerSongStatCollection._create_from_redis_for_rbxid(rbxid)
		
		if rtv.nil?			
			rtv = PlayerSongStatCollection._create_from_db_for_rbxid(rbxid)
			redis_set(PlayerSongStatCollection._redis_cache_key_for_rbxid(rbxid), rtv.to_json_str(), $EXPIRE_TIME)
		end
		return rtv
	end
	
	def self._redis_cache_key_for_rbxid(rbxid)
		return "PlayerSongStatCollection_rbxid(%d)" % [rbxid]
	end
	
	def self._create_from_redis_for_rbxid(rbxid)
		json_str = redis_get(PlayerSongStatCollection._redis_cache_key_for_rbxid(rbxid))
		return nil if json_str.nil?
		rtv = PlayerSongStatCollection.new
		rtv.load_from_json_str(json_str)
		return rtv
	end
	
	def self._create_from_db_for_rbxid(rbxid)
		rtv = PlayerSongStatCollection.new
		player_id = Player.player_rbxid_to_playerid(rbxid)
		PlayerSongStat.where(:player_id => player_id).each { |itr|
			song_key = SongDatabase.songkey_for_songdatabase_id(itr.song_database_id)
			element = rtv.add_songkey(song_key)
			element.BestScore = itr.best_score
			element.PlayCount = itr.play_count
			element.BestGrade = itr.best_grade
		}
		return rtv
	end
end