class AddPlayerSongLaunchClaimedId < ActiveRecord::Migration[5.1]
  def change
    add_column :players, :song_launch_claimed_id, :integer, :default => 0
  end
end
