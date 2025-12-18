class CreateWebNpcVisits < ActiveRecord::Migration[5.1]
  def change
    create_table :web_npc_visits do |t|
      t.timestamps
    end
		add_column :web_npc_visits, :visited, :boolean
		add_reference :web_npc_visits, :web_npc, foreign_key: true
		add_reference :web_npc_visits, :player, foreign_key: true
  end
end
