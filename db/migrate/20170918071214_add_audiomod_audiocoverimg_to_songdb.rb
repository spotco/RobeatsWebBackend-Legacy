class AddAudiomodAudiocoverimgToSongdb < ActiveRecord::Migration[5.1]
  def change
    add_column :song_databases, :audiomod, :integer
    add_column :song_databases, :audiocoverimg, :string
  end
end
