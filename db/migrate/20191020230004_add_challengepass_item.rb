class AddChallengepassItem < ActiveRecord::Migration[5.1]
	def change
		create_table :challenge_pass_items do |t|
			t.timestamps
		end
		add_column :challenge_pass_items, :index, :integer
		add_column :challenge_pass_items, :month_id, :integer
		add_column :challenge_pass_items, :point_count, :integer
		add_column :challenge_pass_items, :reward_type, :integer
		add_column :challenge_pass_items, :reward_count, :integer
		add_column :challenge_pass_items, :reward_id, :integer
		add_column :challenge_pass_items, :vip_required, :boolean, :default => false
		
		add_index :challenge_pass_items, [:month_id,:index], unique: true, :name => "challenge_pass_item_month_index"
	end
end
