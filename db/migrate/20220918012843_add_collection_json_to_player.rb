class AddCollectionJsonToPlayer < ActiveRecord::Migration[5.1]
  def change
    change_table :players, :bulk => true do |t|
      t.string :collection_info_json
    end
  end
end
