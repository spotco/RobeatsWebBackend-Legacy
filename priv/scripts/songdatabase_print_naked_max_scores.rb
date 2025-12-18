ActiveRecord::Base.logger.level = 1
rtv = []
SongDatabase.all.order(:songid).each { |song_database|
    rtv << {
        :SongKey => song_database.songid,
        :MaxScore => song_database.max_score,
        :NakedMaxScore => song_database.naked_max_score,
    }
};
rtv