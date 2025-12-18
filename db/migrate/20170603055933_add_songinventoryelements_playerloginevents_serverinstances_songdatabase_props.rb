class AddSonginventoryelementsPlayerlogineventsServerinstancesSongdatabaseProps < ActiveRecord::Migration[5.1]
  def change
    add_column :player_login_events, :login_time, :timestamp
    add_reference :player_login_events, :player, foreign_key: true
    add_reference :player_login_events, :server_instance, foreign_key: true

    add_column :player_song_inventory_elements, :count, :integer
    add_reference :player_song_inventory_elements, :player, foreign_key: true
    add_reference :player_song_inventory_elements, :song_database, foreign_key: true

    add_column :server_instances, :start_time, :timestamp
    add_column :server_instances, :end_time, :timestamp
    add_column :server_instances, :spid, :integer

    add_column :song_databases, :songid, :integer
    add_column :song_databases, :songname, :string
  end
end
