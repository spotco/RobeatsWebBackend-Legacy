class AddWarningsToPlayer < ActiveRecord::Migration[5.1]
  def change
		add_column :players, :matches_left, :integer, :default => 0
		add_column :players, :has_warning, :boolean, :default => false
		add_column :players, :warning, :string, :default => ""
		add_column :players, :banned, :boolean, :default => false
  end
end
