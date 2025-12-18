class CreateMatchEndEvtPlayers < ActiveRecord::Migration[5.1]
  def change
    create_table :match_end_evt_players do |t|

      t.timestamps
    end
  end
end
