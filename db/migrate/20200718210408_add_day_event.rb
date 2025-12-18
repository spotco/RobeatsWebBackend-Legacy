class AddDayEvent < ActiveRecord::Migration[5.1]
  def change
    create_table :day_events do |t|
      t.timestamps
    end
    add_column :day_events, :day, :integer
		add_column :day_events, :event_id, :integer, :default => 0
    add_column :day_events, :param1, :integer, :default => 0
    add_column :day_events, :param2, :integer, :default => 0
    add_column :day_events, :msg, :string, :default => ""
    add_index :day_events, [:day]
		add_index :day_events, [:day, :event_id], unique: true
  end
end
