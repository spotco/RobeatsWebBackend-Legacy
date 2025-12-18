class AddErrstrToReportEvt < ActiveRecord::Migration[5.1]
  def change
    add_column :report_events, :errstr, :string
  end
end
