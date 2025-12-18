class CreatePlayerLoginEvents < ActiveRecord::Migration[5.1]
  def change
    create_table :player_login_events do |t|

      t.timestamps
    end
  end
end
