class AddNotesToPlayers < ActiveRecord::Migration[5.1]
  def change
		add_column :players, :notes, :string
  end
end
