class CreateMatchEndEvts < ActiveRecord::Migration[5.1]
  def change
    create_table :match_end_evts do |t|

      t.timestamps
    end
  end
end
