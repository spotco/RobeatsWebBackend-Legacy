class CreateMatchStartEvts < ActiveRecord::Migration[5.1]
  def change
    create_table :match_start_evts do |t|

      t.timestamps
    end
  end
end
