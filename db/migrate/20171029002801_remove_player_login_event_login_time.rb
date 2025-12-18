class RemovePlayerLoginEventLoginTime < ActiveRecord::Migration[5.1]
  def change
		remove_column :player_login_events, :login_time, :datetime
  end
end
