class CreateAexErrorReports < ActiveRecord::Migration[5.1]
  def change
    create_table :aex_error_reports do |t|
      t.integer :rbxid
      t.string :errjson

      t.timestamps
    end
    add_reference :aex_error_reports, :player, foreign_key: true
  end
end
