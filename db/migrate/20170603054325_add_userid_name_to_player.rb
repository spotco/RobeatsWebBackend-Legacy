class AddUseridNameToPlayer < ActiveRecord::Migration[5.1]
  def self.up
    add_column :players, :rbxid, :integer
    add_column :players, :rbxname, :string
  end
end
