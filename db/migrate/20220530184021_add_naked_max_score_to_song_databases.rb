class AddNakedMaxScoreToSongDatabases < ActiveRecord::Migration[5.1]
  def change
    add_column :song_databases, :max_score, :integer, :default => 0
    add_reference :song_databases, :max_score_player_song_stat, foreign_key: { to_table: :player_song_stats }
    
    add_column :song_databases, :naked_max_score, :integer, :default => 0
    add_reference :song_databases, :naked_max_score_player_song_stat, foreign_key: { to_table: :player_song_stats }
  end
end
