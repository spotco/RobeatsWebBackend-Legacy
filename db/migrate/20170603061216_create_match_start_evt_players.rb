class CreateMatchStartEvtPlayers < ActiveRecord::Migration[5.1]
  def change
    create_table :match_start_evt_players do |t|

      t.timestamps
    end
  end
end
