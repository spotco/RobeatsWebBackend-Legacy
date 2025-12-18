class MigrateRbxidToBigint < ActiveRecord::Migration[5.1]
  def change
    change_column :players, :rbxid, :bigint
  end
end
