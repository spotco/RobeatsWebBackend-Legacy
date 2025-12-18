class CreateTitleDatabases < ActiveRecord::Migration[5.1]
  def change
    create_table :title_databases do |t|
      t.timestamps
    end
    add_column :title_databases, :title_id, :int, :default => 0
    add_column :title_databases, :name, :string, :default => ""
    add_index :title_databases, [:title_id], unique: true
    
    create_table :player_titles do |t|
      t.timestamps
    end
    add_reference :player_titles, :player, foreign_key: true
    add_reference :player_titles, :title_database, foreign_key: true
    add_index :player_titles, [:player_id, :title_database_id], unique: true
    
    add_column :players, :current_title_id, :int, :default => 0
  end
end