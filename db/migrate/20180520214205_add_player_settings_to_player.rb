class AddPlayerSettingsToPlayer < ActiveRecord::Migration[5.1]
  def change
    add_column :players, :player_settings, :string, :default => ""
  end
end
