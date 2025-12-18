class PlayerLoginEvent < ApplicationRecord
  belongs_to :player
  #belongs_to :server_instance
end
