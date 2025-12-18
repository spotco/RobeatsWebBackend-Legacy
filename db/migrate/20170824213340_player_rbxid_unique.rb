class PlayerRbxidUnique < ActiveRecord::Migration[5.1]
  def change
    add_index :players, :rbxid, unique: true
  end
end
