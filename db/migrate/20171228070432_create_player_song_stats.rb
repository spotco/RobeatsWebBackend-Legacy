class CreatePlayerSongStats < ActiveRecord::Migration[5.1]
  def change
    create_table :player_song_stats do |t|
      t.timestamps
    end
		add_column :player_song_stats, :best_score, :integer, null: false, default: 0
		add_column :player_song_stats, :play_count, :integer, null: false, default: 0
		add_column :player_song_stats, :best_grade, :integer, null: false, default: 0
		add_column :player_song_stats, :best_score_time, :datetime, null: false, default: -> { "CURRENT_TIMESTAMP" }
		
		add_column :player_song_stats, :best_play_json, :string, null: false, default: '{}'
		add_column :player_song_stats, :best_play_gear_json, :string, null: false, default: '{}'
		
		add_reference :player_song_stats, :song_database, foreign_key: true
		add_reference :player_song_stats, :player, foreign_key: true
		
		add_index :player_song_stats, :best_score
  end
end
