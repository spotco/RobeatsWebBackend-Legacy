class CreateNewsEntries < ActiveRecord::Migration[5.1]
  def change
    create_table :news_entries do |t|
      t.string :newsjson
      t.timestamps
    end
  end
end
