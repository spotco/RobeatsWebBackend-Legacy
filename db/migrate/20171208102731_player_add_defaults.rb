class PlayerAddDefaults < ActiveRecord::Migration[5.1]
  def change
		change_column_default :players, :rbxname, "DEFAULT"
		change_column_default :players, :tutorial_stage, 0
		change_column_default :players, :coin_currency, 0
		change_column_default :players, :star_currency, 0
  end
end
