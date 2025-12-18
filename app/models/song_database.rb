require_dependency 'playerblob_list_type'
require_dependency 'bihash'

class SongDatabase < ApplicationRecord
  # :songid,
  # :songname
  # :difficulty
  # :audiomod
  # :audiocoverimg
  # :vip
  # :priority
	
  # add_column :song_databases, :is_remix, :boolean, :default => false
  # add_column :song_databases, :color1, :integer, :default => -1
  # add_column :song_databases, :color2, :integer, :default => -1
  
  # add_column :song_databases, :max_score, :integer, :default => 0
  # add_reference :song_databases, :max_score_player_song_stat_id, foreign_key: { to_table: :player_song_stats }
	def max_score_player_song_stat() return PlayerSongStat.where(:id => max_score_player_song_stat_id).first end
	
  # add_column :song_databases, :naked_max_score, :integer, :default => 0
  # add_reference :song_databases, :naked_max_score_player_song_stat_id, foreign_key: { to_table: :player_song_stats }
	def naked_max_score_player_song_stat() return PlayerSongStat.where(:id => naked_max_score_player_song_stat_id).first end
  
	@@songkey_to_songdatabaseid = BiHash.new

  has_many :match_start_evts
  has_many :match_end_evts
  has_many :song_shop_sales

  def self.get_create_songdatabase(songid, name=nil, difficulty=nil)
    if songid == nil
      throw "SongDatabase.get_create_songdatabase songid must be non-nil"
    end

    tar_songdatabase = SongDatabase.find_by(songid: songid)
    need_save = false
    if tar_songdatabase == nil
      tar_songdatabase = SongDatabase.new()
      tar_songdatabase.songid = songid
      if name != nil
        tar_songdatabase.songname = name
      end

      if tar_songdatabase.valid? == false
        throw tar_songdatabase.errors.full_messages
      end

      need_save = true
    end
    if name != nil
      if tar_songdatabase.songname != name
        tar_songdatabase.songname = name
        need_save = true
      end
    end
    if difficulty != nil
      if tar_songdatabase.difficulty != difficulty
        tar_songdatabase.difficulty = difficulty
        need_save = true
      end
    end

    if need_save
      tar_songdatabase.save()
    end

    return tar_songdatabase
  end
	
	def self.clear_cache()
		@@songkey_to_songdatabaseid.clear()
	end
	
	def self._db_songdatabase_id_for_songkey(songkey)
		tar_songdatabase = SongDatabase.where(:songid => songkey).first
		throw "cannot find songid(%d)" % [songkey] if tar_songdatabase.nil?
		@@songkey_to_songdatabaseid.set_a_b(songkey, tar_songdatabase.id)
		return tar_songdatabase.id
	end
	
	def self._db_songkey_for_song_database_id(songdatabase_id)
		tar_songdatabase = SongDatabase.where(:id => songdatabase_id).first
		throw "cannot find id(%d)" % [songdatabase_id] if tar_songdatabase.nil?
		@@songkey_to_songdatabaseid.set_a_b(tar_songdatabase.songid, tar_songdatabase.id)
		return tar_songdatabase.songid
	end
	
	def self.songdatabase_id_for_songkey(songkey)
		if !@@songkey_to_songdatabaseid.contains_a(songkey)
			SongDatabase._db_songdatabase_id_for_songkey(songkey)
		end
		return @@songkey_to_songdatabaseid.get_a(songkey)
	end
	
	def self.songkey_for_songdatabase_id(songdatabase_id)
		if !@@songkey_to_songdatabaseid.contains_b(songdatabase_id)
			SongDatabase._db_songkey_for_song_database_id(songdatabase_id)
		end
		return @@songkey_to_songdatabaseid.get_b(songdatabase_id)
	end
	
end
