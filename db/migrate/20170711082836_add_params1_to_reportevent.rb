class AddParams1ToReportevent < ActiveRecord::Migration[5.1]
  def change
    add_column :report_events, :param1, :integer
    add_column :report_events, :param2, :integer
  end
end
