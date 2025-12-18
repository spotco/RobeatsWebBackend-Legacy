class RemoveJsonFromPlayerSongStats < ActiveRecord::Migration[5.1]
  def change
    remove_column :player_song_stats, :best_play_json, :string
    remove_column :player_song_stats, :best_play_gear_json, :string
  end
end
