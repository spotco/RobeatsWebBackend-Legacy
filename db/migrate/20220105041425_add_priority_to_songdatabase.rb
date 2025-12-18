class AddPriorityToSongdatabase < ActiveRecord::Migration[5.1]
  def change
    add_column :song_databases, :priority, :integer, :default => 2
  end
end
