class AddDifficultyToSongdatabase < ActiveRecord::Migration[5.1]
  def change
    add_column :song_databases, :difficulty, :integer
  end
end
