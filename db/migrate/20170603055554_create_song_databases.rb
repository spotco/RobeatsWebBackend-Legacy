class CreateSongDatabases < ActiveRecord::Migration[5.1]
  def change
    create_table :song_databases do |t|

      t.timestamps
    end
  end
end
