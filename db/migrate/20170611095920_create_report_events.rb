class CreateReportEvents < ActiveRecord::Migration[5.1]
  def change
    create_table :report_events do |t|
      t.integer :evtid
      t.timestamps
    end
    add_reference :report_events, :server_instance, foreign_key: true
  end
end
