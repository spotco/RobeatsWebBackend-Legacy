class AddRecruitmentStateToGuilds < ActiveRecord::Migration[5.1]
	def change
		add_column :guilds, :recruitment_state, :integer, :default => 0
	end
end
