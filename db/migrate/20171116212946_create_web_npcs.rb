class CreateWebNpcs < ActiveRecord::Migration[5.1]
  def change
    create_table :web_npcs do |t|
      t.timestamps
    end
		add_column :web_npcs, :purchase_tier, :integer
		add_column :web_npcs, :unfiltered_message, :string
		add_column :web_npcs, :filtered_message, :string
		add_column :web_npcs, :approved, :boolean
		add_column :web_npcs, :blocked, :boolean
		add_reference :web_npcs, :player, foreign_key: true
  end
end
