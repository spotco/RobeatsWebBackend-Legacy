class AddTutorialstageCoincurrencyStarcurrencyToPlayer < ActiveRecord::Migration[5.1]
  def self.up
    add_column :players, :tutorial_stage, :integer
    add_column :players, :coin_currency, :integer
    add_column :players, :star_currency, :integer
  end
end
