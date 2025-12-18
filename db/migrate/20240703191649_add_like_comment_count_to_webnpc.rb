class AddLikeCommentCountToWebnpc < ActiveRecord::Migration[5.1]
	def change
		change_table :web_npcs, :bulk => true do |t|
			t.integer :like_count
			t.integer :comment_count
			t.boolean :disable_comments
		end
		change_column_default :web_npcs, :like_count, from: nil, to: 0
		change_column_default :web_npcs, :comment_count, from: nil, to: 0
		change_column_default :web_npcs, :disable_comments, from: nil, to: false
	end
end
