class CreateServerInstances < ActiveRecord::Migration[5.1]
  def change
    create_table :server_instances do |t|

      t.timestamps
    end
  end
end
