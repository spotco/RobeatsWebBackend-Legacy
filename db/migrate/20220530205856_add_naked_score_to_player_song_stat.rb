class AddNakedScoreToPlayerSongStat < ActiveRecord::Migration[5.1]
  def change
    change_table :player_song_stats, :bulk => true do |t|
      t.integer :best_naked_score
      t.float :best_score_accuracy
    end
    change_column_default :player_song_stats, :best_naked_score, from: nil, to: 0
    change_column_default :player_song_stats, :best_score_accuracy, from: nil, to: 0.0
  end
end
