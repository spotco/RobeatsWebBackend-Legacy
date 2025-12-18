class AddDayToNewsEntry < ActiveRecord::Migration[5.1]
  def change
    add_column :news_entries, :day, :integer
  end
end
